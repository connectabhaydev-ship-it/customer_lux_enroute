import 'dart:async';

import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_details_state.dart';

/// One trip ([tripId]) kept up to date while its screen is open: a push
/// about it replaces it ([BookingUpdatesUseCase.updates]). Cached per trip,
/// so a trip opened from a notification shows at once, then refreshes.
class TripDetailsCubit extends HydratedCubit<TripDetailsState> {
  TripDetailsCubit({
    required this.tripId,
    required BookingUpdatesUseCase bookingUpdates,
  }) : _updates = bookingUpdates,
       super(const TripDetailsState()) {
    _updatesSub = _updates.updates
        .where((booking) => booking.id == tripId)
        .listen(_onBookingUpdated);
  }

  final String tripId;
  final BookingUpdatesUseCase _updates;
  late final StreamSubscription<BookingEntity> _updatesSub;

  @override
  String get id => tripId;

  /// Opened with the trip ([trip], from a list): shown as is, no call.
  /// Opened by id only (notification): the cached trip shows while it is
  /// fetched once; with nothing cached the screen waits for it.
  Future<void> open([TripEntity? trip]) async {
    if (trip != null) {
      emit(state.copyWith(trip: trip, apiStatus: ApiStatus.success));
      return;
    }
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    // The result arrives through [_onBookingUpdated]; only errors here.
    final result = await _updates.refresh(tripId);
    if (isClosed) return;
    result.fold(
      (error) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: error is RequestCancelledException
              ? null
              : error.toString(),
        ),
      ),
      (_) {},
    );
  }

  void _onBookingUpdated(BookingEntity booking) {
    final trip = TripModel.fromBooking(booking);
    if (trip == null || isClosed) return;
    emit(state.copyWith(trip: trip, apiStatus: ApiStatus.success));
  }

  @override
  Future<void> close() async {
    await _updatesSub.cancel();
    return super.close();
  }

  /// Restores the trip only (no status or error).
  @override
  TripDetailsState? fromJson(Map<String, dynamic> json) {
    try {
      final trip = json['trip'];
      if (trip is! Map) return null;
      return TripDetailsState(
        trip: TripModel.fromJson(Map<String, dynamic>.from(trip)),
      );
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(TripDetailsState state) {
    final trip = state.trip;
    return trip == null ? null : {'trip': TripModel.fromEntity(trip).toJson()};
  }
}
