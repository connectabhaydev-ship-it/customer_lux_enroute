import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_rating.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../domain/entities/rate_driver_params.dart';
import '../../domain/use_cases/rating_use_case.dart';

part 'rate_driver_state.dart';

/// Rate Driver after a completed ride (`POST /api/rating/user`): stars
/// (0–5), feedback questions, a tip and remarks, or Skip. What it changed is
/// published on [BookingUpdatesUseCase], so Trip Details and Trip History
/// show the rating and tip and drop the rate button without a fetch (the
/// booking is re-read only if the response has no object).
// cache: off — a one-off form that charges a tip, nothing to restore
class RateDriverCubit extends Cubit<RateDriverState> {
  RateDriverCubit({
    required this._bookingId,
    required RatingUseCase ratingUseCase,
    required BookingUpdatesUseCase bookingUpdates,
  }) : _rating = ratingUseCase,
       _updates = bookingUpdates,
       super(const RateDriverState());

  final String _bookingId;
  final RatingUseCase _rating;
  final BookingUpdatesUseCase _updates;

  void setRating(int rating) =>
      emit(state.edit(rating: rating.clamp(0, AppConstants.ratingMaxStars)));

  /// Picks [option]; picking the chosen one again removes the tip.
  void selectTip(TipOption option) =>
      emit(state.edit(tip: () => state.tip == option ? null : option));

  /// Selects or unselects a feedback question.
  void toggleQuestion(String id) => emit(
    state.edit(
      questionIds: state.questionIds.contains(id)
          ? [
              for (final q in state.questionIds)
                if (q != id) q,
            ]
          : [...state.questionIds, id],
    ),
  );

  /// Sends the rating; [otherTip] is the typed amount when the tip is
  /// [TipOption.other].
  Future<void> submit({required String remarks, num? otherTip}) => _send(
    skipped: false,
    call: () => _rating.rateDriver(
      RateDriverParams(
        bookingId: _bookingId,
        rating: state.rating,
        remarks: remarks,
        questionIds: state.questionIds,
        tip: state.tip?.amount ?? (state.tip == null ? null : otherTip),
      ),
    ),
  );

  Future<void> skip() =>
      _send(skipped: true, call: () => _rating.skipRating(_bookingId));

  Future<void> _send({
    required bool skipped,
    required Future<
      Either<Exception, ({BookingRating? rating, String message})>
    >
    Function()
    call,
  }) async {
    if (state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(state.sending(ApiStatus.loading, skipped: skipped));
    final result = await call();
    await result.fold<Future<void>>((e) async {
      if (e is ConflictException) return _onTipRunning(e);
      if (isClosed) return;
      emit(
        e is RequestCancelledException
            ? state.sending(ApiStatus.initial)
            : state.sending(ApiStatus.error, errorMessage: e.toString()),
      );
    }, (result) async => _onSent(result.rating, result.message));
  }

  void _onSent(BookingRating? rating, String message) {
    if (rating != null) {
      _updates.publishRating(rating);
    } else {
      unawaited(_updates.refresh(_bookingId));
    }
    if (isClosed) return;
    emit(state.sending(ApiStatus.success, successMessage: message));
  }

  /// 409: an earlier send is still charging the tip. Waits, re-reads the
  /// booking, and is done if that send rated it.
  Future<void> _onTipRunning(ConflictException e) async {
    final result = await _updates.refreshAfter(
      AppConstants.tipChargeWait,
      _bookingId,
    );
    if (isClosed) return;
    final done = result.fold(
      (_) => false,
      (b) => b.userRatingId != null || b.isRatingSkippedByUser,
    );
    emit(
      done
          ? state.sending(ApiStatus.success, successMessage: '')
          : state.sending(ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
