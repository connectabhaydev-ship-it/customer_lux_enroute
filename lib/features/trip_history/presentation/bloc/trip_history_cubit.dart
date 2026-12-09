import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/entities/booking_live_event.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../../booking/domain/use_cases/booking_use_case.dart';
import '../../../booking/domain/use_cases/ride_tracking_use_case.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_history_state.dart';

/// Upcoming and past trips, cached so the tab opens with the last data, then
/// refreshed silently from `GET /api/booking` (upcoming =
/// `presentAndFuture`, past = `past`; first page each). Pull to refresh
/// reloads only the tab it's on. A booking that
/// changes (push) is replaced in place from [BookingUpdatesUseCase], never by
/// reloading the lists. Each upcoming trip follows its booking topic
/// ([RideTrackingUseCase.bookingEvents]), so its card moves at once with
/// no call; a new driver or the end of the ride fetches it once.
class TripHistoryCubit extends HydratedCubit<TripHistoryState> {
  TripHistoryCubit({
    required BookingUseCase bookingUseCase,
    required BookingUpdatesUseCase bookingUpdates,
    required RideTrackingUseCase rideTracking,
    TripHistoryState? initialState,
  }) : _bookings = bookingUseCase,
       _updates = bookingUpdates,
       _tracking = rideTracking,
       super(initialState ?? const TripHistoryState()) {
    _updatesSub = bookingUpdates.updates.listen(_onBookingUpdated);
    _syncLive(state.upcoming);
  }

  final BookingUseCase _bookings;
  final BookingUpdatesUseCase _updates;
  final RideTrackingUseCase _tracking;
  late final StreamSubscription<BookingEntity> _updatesSub;

  /// The booking topic per upcoming trip id.
  final Map<String, StreamSubscription<BookingLiveEvent>> _live = {};

  /// Tabs whose list is being fetched, so a tab never loads twice at once.
  final Set<TripHistoryTab> _inFlight = {};

  /// Loads both lists in parallel, once when the screen is first opened.
  // TODO(trips): loading further pages.
  Future<void> load() => _fetch(TripHistoryTab.values);

  /// Pull to refresh on [tab]: reloads that tab's list only.
  Future<void> refresh(TripHistoryTab tab) => _fetch([tab]);

  /// Fetches the first page of [tabs] silently: shown trips stay until the
  /// new ones arrive, and on a failure (toast only). Other tabs are untouched.
  Future<void> _fetch(List<TripHistoryTab> tabs) async {
    final pending = [
      for (final t in tabs)
        if (!_inFlight.contains(t)) t,
    ];
    if (pending.isEmpty) return;
    _inFlight.addAll(pending);
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final results = await [for (final t in pending) _page(t)].wait;
    _inFlight.removeAll(pending);
    if (isClosed) return;
    final byTab = {
      for (var i = 0; i < pending.length; i++) pending[i]: results[i],
    };
    List<TripEntity>? trips(TripHistoryTab tab) =>
        byTab[tab]?.fold((_) => null, (trips) => trips);
    final error = results
        .map((r) => r.fold((e) => e, (_) => null))
        .nonNulls
        .firstOrNull;
    emit(
      state.copyWith(
        upcoming: trips(TripHistoryTab.upcoming),
        past: trips(TripHistoryTab.past),
        apiStatus: _inFlight.isNotEmpty
            ? ApiStatus.loading
            : error == null
            ? ApiStatus.success
            : ApiStatus.error,
        errorMessage: error == null || error is RequestCancelledException
            ? null
            : error.toString(),
      ),
    );
  }

  Future<Either<Exception, List<TripEntity>>> _page(TripHistoryTab tab) async {
    final result = await _bookings.getBookings(
      time: tab.timeFilter,
      offset: 0,
      limit: AppConstants.defaultPageSize,
      sortBy: tab.sortBy,
      sortOrder: tab.sortOrder,
    );
    return result.map(
      (page) => [
        for (final booking in page.bookings) ?TripModel.fromBooking(booking),
      ],
    );
  }

  /// Puts the changed trip at the top of the list its status belongs to
  /// (both tabs are sorted latest updated first), removing it from the other.
  void _onBookingUpdated(BookingEntity booking) {
    final trip = TripModel.fromBooking(booking);
    if (trip == null || isClosed) return;
    final upcoming = [...state.upcoming]..removeWhere((t) => t.id == trip.id);
    final past = [...state.past]..removeWhere((t) => t.id == trip.id);
    (trip.status.isUpcoming ? upcoming : past).insert(0, trip);
    emit(state.copyWith(upcoming: upcoming, past: past));
  }

  @override
  void onChange(Change<TripHistoryState> change) {
    super.onChange(change);
    if (!identical(change.currentState.upcoming, change.nextState.upcoming)) {
      _syncLive(change.nextState.upcoming);
    }
  }

  /// Follows exactly the upcoming trips' topics.
  void _syncLive(List<TripEntity> upcoming) {
    final ids = {for (final t in upcoming) t.id};
    _live.removeWhere((id, sub) {
      if (ids.contains(id)) return false;
      unawaited(sub.cancel());
      return true;
    });
    for (final id in ids) {
      _live[id] ??= _tracking.bookingEvents(id).listen(_onLiveEvent);
    }
  }

  /// Applied to the card in place; a finished ride moves to the top of
  /// Past. The retained state that arrives on subscribe changes nothing when
  /// the card is current.
  void _onLiveEvent(BookingLiveEvent event) {
    if (isClosed) return;
    final trip = state.upcoming
        .where((t) => t.id == event.bookingId)
        .firstOrNull;
    if (trip == null) return;
    final next = TripModel.applyLive(trip, event);
    if (next != trip) {
      if (next.status.isUpcoming) {
        emit(
          state.copyWith(
            upcoming: [
              for (final t in state.upcoming) t.id == next.id ? next : t,
            ],
          ),
        );
      } else {
        emit(
          state.copyWith(
            upcoming: [...state.upcoming]..removeWhere((t) => t.id == next.id),
            past: [next, ...state.past.where((t) => t.id != next.id)],
          ),
        );
      }
    }
    if (TripModel.needsFetch(trip, event)) {
      unawaited(_updates.refresh(event.bookingId));
    }
  }

  @override
  Future<void> close() async {
    await _updatesSub.cancel();
    await [for (final sub in _live.values) sub.cancel()].wait;
    _live.clear();
    return super.close();
  }

  /// Restores the trips only (no status or error).
  @override
  TripHistoryState? fromJson(Map<String, dynamic> json) {
    try {
      List<TripModel> trips(String key) => [
        for (final item in json[key] as List? ?? const [])
          TripModel.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
      return TripHistoryState(upcoming: trips('upcoming'), past: trips('past'));
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(TripHistoryState state) => {
    'upcoming': [
      for (final t in state.upcoming) TripModel.fromEntity(t).toJson(),
    ],
    'past': [for (final t in state.past) TripModel.fromEntity(t).toJson()],
  };
}
