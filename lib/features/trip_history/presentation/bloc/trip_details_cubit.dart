import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/entities/booking_live_event.dart';
import '../../../booking/domain/entities/booking_rating.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../../booking/domain/use_cases/ride_tracking_use_case.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_details_state.dart';

/// One trip ([tripId]) kept up to date while its screen is open: a push
/// about it replaces it ([BookingUpdatesUseCase.updates]), and while it is
/// upcoming its booking topic ([RideTrackingUseCase.bookingEvents]) moves
/// the status and destination at once, with no call. A new driver or the
/// end of the ride fetches the trip once (driver details, final fare).
/// Cached per trip, so a trip opened from a notification shows at once,
/// then refreshes. Active Ride adds [pollWhileOffline]: a fetch every
/// [pollInterval] only while the booking isn't live on MQTT.
class TripDetailsCubit extends HydratedCubit<TripDetailsState> {
  TripDetailsCubit({
    required this.tripId,
    required BookingUpdatesUseCase bookingUpdates,
    required RideTrackingUseCase rideTracking,
    this.pollInterval = RealtimeConstants.offlinePollInterval,
  }) : _updates = bookingUpdates,
       _tracking = rideTracking,
       super(const TripDetailsState()) {
    _updatesSub = _updates.updates
        .where((booking) => booking.id == tripId)
        .listen(_onBookingUpdated);
    _ratingsSub = _updates.ratings
        .where((rating) => rating.bookingId == tripId)
        .listen(_onRated);
  }

  final String tripId;
  final Duration pollInterval;
  final BookingUpdatesUseCase _updates;
  final RideTrackingUseCase _tracking;
  late final StreamSubscription<BookingEntity> _updatesSub;
  late final StreamSubscription<BookingRating> _ratingsSub;

  /// The booking topic, followed while the trip is upcoming.
  StreamSubscription<BookingLiveEvent>? _liveSub;

  Timer? _poll;

  @override
  String get id => tripId;

  /// Opened with the trip ([trip], from a list): shown as is, no call.
  /// Opened by id only (notification): the cached trip shows while it is
  /// fetched once; with nothing cached the screen waits for it.
  Future<void> open([TripEntity? trip]) async {
    if (trip != null) {
      _emitTrip(trip);
      return;
    }
    _syncLive();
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

  /// Active Ride: while the driver is on the way and the booking isn't live
  /// on MQTT, fetches the trip every [pollInterval] (silent: the result
  /// replaces the trip, a failure is only logged). Skipped in the
  /// background; stops when the ride ends or the cubit closes.
  void pollWhileOffline() {
    _poll ??= Timer.periodic(pollInterval, (_) => _onPollTick());
  }

  void _onPollTick() {
    if (isClosed) return;
    final status = state.trip?.status;
    if (status != null && !status.isUpcoming) {
      _poll?.cancel();
      return;
    }
    final app = WidgetsBinding.instance.lifecycleState;
    final foreground = app == null || app == AppLifecycleState.resumed;
    if (!(status?.isUnderway ?? false) ||
        !foreground ||
        _tracking.isLive(tripId)) {
      return;
    }
    unawaited(_updates.refresh(tripId));
  }

  void _onBookingUpdated(BookingEntity booking) {
    final trip = TripModel.fromBooking(booking);
    if (trip == null || isClosed) return;
    _emitTrip(trip);
  }

  /// A rating or tip result carries all it changes: no fetch.
  void _onRated(BookingRating rating) {
    final trip = state.trip;
    if (trip == null || isClosed) return;
    _emitTrip(TripModel.applyRating(trip, rating));
  }

  void _emitTrip(TripEntity trip) {
    emit(state.copyWith(trip: trip, apiStatus: ApiStatus.success));
    _syncLive();
  }

  /// Follows the booking topic while the trip (cached or loaded) is
  /// upcoming; stops once it is over.
  void _syncLive() {
    final live = state.trip?.status.isUpcoming ?? true;
    if (live && _liveSub == null) {
      _liveSub = _tracking.bookingEvents(tripId).listen(_onLiveEvent);
    } else if (!live && _liveSub != null) {
      unawaited(_liveSub?.cancel());
      _liveSub = null;
    }
  }

  /// Status and destination are applied locally. The retained state that
  /// arrives on subscribe changes nothing when the trip is current.
  void _onLiveEvent(BookingLiveEvent event) {
    final trip = state.trip;
    if (trip == null || isClosed) return;
    final next = TripModel.applyLive(trip, event);
    if (next != trip) {
      emit(state.copyWith(trip: next, apiStatus: ApiStatus.success));
    }
    if (TripModel.needsFetch(trip, event)) {
      unawaited(_updates.refresh(tripId));
    }
    _syncLive();
  }

  @override
  Future<void> close() async {
    _poll?.cancel();
    await _updatesSub.cancel();
    await _ratingsSub.cancel();
    await _liveSub?.cancel();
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
