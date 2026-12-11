import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_rating.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../domain/entities/retry_tip_params.dart';
import '../../domain/use_cases/rating_use_case.dart';

part 'retry_tip_state.dart';

/// "Retry Tip" on Trip Details (`POST /api/rating/user/tip`), with the
/// amount and card chosen in the sheet; the server never charges a paid tip
/// twice. The result goes out on [BookingUpdatesUseCase], so the trip shows
/// the new tip status without a fetch.
// cache: off — a one-off payment action
class RetryTipCubit extends Cubit<RetryTipState> {
  RetryTipCubit({
    required this._bookingId,
    required RatingUseCase ratingUseCase,
    required BookingUpdatesUseCase bookingUpdates,
  }) : _rating = ratingUseCase,
       _updates = bookingUpdates,
       super(const RetryTipState());

  final String _bookingId;
  final RatingUseCase _rating;
  final BookingUpdatesUseCase _updates;

  /// Without [tip] or [cardId] the server uses the booking's.
  Future<void> retry({num? tip, String? cardId}) async {
    if (state.apiStatus.isLoading) return;
    emit(const RetryTipState(apiStatus: ApiStatus.loading));
    final result = await _rating.retryTip(
      RetryTipParams(bookingId: _bookingId, tip: tip, cardId: cardId),
    );
    await result.fold(_onError, (r) => _onSent(r.rating, r.message));
  }

  Future<void> _onError(Exception e) async {
    if (e is ConflictException) return _onTipRunning(e);
    if (isClosed) return;
    emit(
      e is RequestCancelledException
          ? const RetryTipState()
          : RetryTipState(
              apiStatus: ApiStatus.error,
              errorMessage: e.toString(),
            ),
    );
  }

  /// Updates the trip even if the screen has closed meanwhile.
  Future<void> _onSent(BookingRating? rating, String message) async {
    if (rating != null) {
      _updates.publishRating(rating);
    } else {
      await _updates.refresh(_bookingId);
    }
    if (isClosed) return;
    final declined = rating != null && rating.tipStatus != TipStatus.completed;
    emit(
      declined
          ? RetryTipState(
              apiStatus: ApiStatus.error,
              errorMessage: rating.tipFailureReason ?? message,
            )
          : RetryTipState(
              apiStatus: ApiStatus.success,
              successMessage: message,
            ),
    );
  }

  /// 409: a tip charge for this ride is already running. Waits, re-reads the
  /// booking, and succeeds if that charge went through.
  Future<void> _onTipRunning(ConflictException e) async {
    final result = await _updates.refreshAfter(
      AppConstants.tipChargeWait,
      _bookingId,
    );
    if (isClosed) return;
    final paid = result.fold(
      (_) => false,
      (b) => b.payment.transactionStatusForTip == TipStatus.completed,
    );
    emit(
      paid
          ? const RetryTipState(
              apiStatus: ApiStatus.success,
              successMessage: '',
            )
          : RetryTipState(
              apiStatus: ApiStatus.error,
              errorMessage: e.toString(),
            ),
    );
  }
}
