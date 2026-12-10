import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../domain/entities/rate_driver_params.dart';
import '../../domain/use_cases/rating_use_case.dart';

part 'rate_driver_state.dart';

/// Rate Driver after a completed ride (`POST /api/rating/user`): stars
/// (0–5), feedback questions, a tip and remarks, or Skip. The response is
/// the updated booking; it is published on [BookingUpdatesUseCase], so Trip
/// Details and Trip History drop the rate button without a fetch (one is
/// re-read only if the response has no booking).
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
      Either<Exception, ({BookingEntity? booking, String message})>
    >
    Function()
    call,
  }) async {
    if (state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(state.sending(ApiStatus.loading, skipped: skipped));
    final result = await call();
    if (isClosed) return;
    emit(
      result.fold(
        (e) => e is RequestCancelledException
            ? state.sending(ApiStatus.initial)
            : state.sending(ApiStatus.error, errorMessage: e.toString()),
        (result) {
          switch (result.booking) {
            case final booking?:
              _updates.publish(booking);
            case null:
              unawaited(_updates.refresh(_bookingId));
          }
          return state.sending(
            ApiStatus.success,
            successMessage: result.message,
          );
        },
      ),
    );
  }
}
