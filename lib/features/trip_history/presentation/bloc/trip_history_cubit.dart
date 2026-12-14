import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../booking/domain/entities/booking_live_event.dart';
import '../../../booking/domain/entities/booking_rating.dart';
import '../../../booking/domain/use_cases/booking_updates_use_case.dart';
import '../../../booking/domain/use_cases/booking_use_case.dart';
import '../../../booking/domain/use_cases/ride_tracking_use_case.dart';
import '../../data/models/trip_model.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_history_state.dart';

/// Upcoming and past trips, cached so the tab opens with the last data, then
/// refreshed silently from `GET /api/booking` (upcoming =
/// `presentAndFuture`, past = `past`), page by page on scroll. Pull to
/// refresh reloads only the tab it's on, from its first page. A booking that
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
    _ratingsSub = bookingUpdates.ratings.listen(_onRated);
    _syncLive(state.upcoming);
  }

  final BookingUseCase _bookings;
  final BookingUpdatesUseCase _updates;
  final RideTrackingUseCase _tracking;
  late final StreamSubscription<BookingEntity> _updatesSub;
  late final StreamSubscription<BookingRating> _ratingsSub;

  /// The booking topic per upcoming trip id.
  final Map<String, StreamSubscription<BookingLiveEvent>> _live = {};

  /// Tabs whose list is being fetched, so a tab never loads twice at once.
  final Set<TripHistoryTab> _inFlight = {};

  /// Where each tab's next page starts; replaced when the tab is reloaded.
  final Map<TripHistoryTab, _Paging> _paging = {
    for (final tab in TripHistoryTab.values) tab: _Paging(),
  };

  /// Dashboard start: loads only when no trip is stored. Stored trips are
  /// kept current by their booking topics.
  Future<void> loadIfEmpty() async {
    if (state.upcoming.isEmpty && state.past.isEmpty) await load();
  }

  /// Trip History first opened: loads unless this session already did.
  Future<void> loadOnce() async {
    if (!state.apiStatus.isSuccess) await load();
  }

  /// Loads the first page of both lists in parallel.
  Future<void> load() => _fetch(TripHistoryTab.values);

  /// Pull to refresh on [tab]: reloads that tab's list only.
  Future<void> refresh(TripHistoryTab tab) => _fetch([tab]);

  /// Scrolled near the end of [tab]: appends its next page (trips already
  /// shown are skipped). New upcoming trips are followed live like the rest.
  /// A failure keeps the list (toast only).
  Future<void> loadMore(TripHistoryTab tab) async {
    if (!state.hasMore.contains(tab) ||
        state.loadingMore.contains(tab) ||
        _inFlight.contains(tab)) {
      return;
    }
    final paging = _paging[tab]!;
    emit(
      state.copyWith(
        loadingMore: {...state.loadingMore, tab},
        clearError: true,
      ),
    );
    final result = await _page(tab, offset: paging.offset(state.trips(tab)));
    // Reloaded from the first page meanwhile: this page is stale.
    if (isClosed ||
        _inFlight.contains(tab) ||
        !identical(paging, _paging[tab])) {
      return;
    }
    final loadingMore = {...state.loadingMore}..remove(tab);
    result.fold(
      (e) => emit(
        state.copyWith(loadingMore: loadingMore, errorMessage: _message(e)),
      ),
      (page) {
        paging.add(page);
        final shown = state.trips(tab);
        final ids = {for (final t in shown) t.id};
        final trips = [...shown, ...page.trips.where((t) => ids.add(t.id))];
        emit(
          state.copyWith(
            upcoming: tab == TripHistoryTab.upcoming ? trips : null,
            past: tab == TripHistoryTab.past ? trips : null,
            hasMore: _hasMore({tab: page}),
            loadingMore: loadingMore,
          ),
        );
      },
    );
  }

  /// [TripHistoryState.hasMore] after [pages] loaded: a full page means there
  /// may be another one.
  Set<TripHistoryTab> _hasMore(Map<TripHistoryTab, _TripPage> pages) => {
    ...state.hasMore.where((tab) => !pages.containsKey(tab)),
    for (final MapEntry(key: tab, value: page) in pages.entries)
      if (page.received >= AppConstants.defaultPageSize) tab,
  };

  static String? _message(Exception? e) =>
      e is RequestCancelledException ? null : e?.toString();

  /// Fetches the first page of [tabs] silently: shown trips stay until the
  /// new ones arrive, and on a failure (toast only). Other tabs are untouched.
  Future<void> _fetch(List<TripHistoryTab> tabs) async {
    final pending = [
      for (final t in tabs)
        if (!_inFlight.contains(t)) t,
    ];
    if (pending.isEmpty) return;
    _inFlight.addAll(pending);
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        loadingMore: state.loadingMore.difference(pending.toSet()),
        clearError: true,
      ),
    );
    final results = await [for (final t in pending) _page(t)].wait;
    _inFlight.removeAll(pending);
    if (isClosed) return;
    final pages = {
      for (var i = 0; i < pending.length; i++)
        pending[i]: ?results[i].fold((_) => null, (page) => page),
    };
    for (final MapEntry(key: tab, value: page) in pages.entries) {
      _paging[tab] = _Paging()..add(page);
    }
    final error = results
        .map((r) => r.fold((e) => e, (_) => null))
        .nonNulls
        .firstOrNull;
    emit(
      state.copyWith(
        upcoming: pages[TripHistoryTab.upcoming]?.trips,
        past: pages[TripHistoryTab.past]?.trips,
        hasMore: _hasMore(pages),
        apiStatus: _inFlight.isNotEmpty
            ? ApiStatus.loading
            : error == null
            ? ApiStatus.success
            : ApiStatus.error,
        errorMessage: _message(error),
      ),
    );
  }

  Future<Either<Exception, _TripPage>> _page(
    TripHistoryTab tab, {
    int offset = 0,
  }) async {
    final result = await _bookings.getBookings(
      time: tab.timeFilter,
      offset: offset,
      limit: AppConstants.defaultPageSize,
      sortBy: tab.sortBy,
      sortOrder: tab.sortOrder,
    );
    return result.map(
      (page) => (
        trips: [
          for (final booking in page.bookings) ?TripModel.fromBooking(booking),
        ],
        received: page.bookings.length,
      ),
    );
  }

  /// Puts the changed trip at the top of the list its status belongs to
  /// (Upcoming is latest updated first, Past most recently finished first),
  /// removing it from the other.
  void _onBookingUpdated(BookingEntity booking) {
    final trip = TripModel.fromBooking(booking);
    if (trip == null || isClosed) return;
    _trackMove(trip);
    final upcoming = [...state.upcoming]..removeWhere((t) => t.id == trip.id);
    final past = [...state.past]..removeWhere((t) => t.id == trip.id);
    (trip.status.isUpcoming ? upcoming : past).insert(0, trip);
    emit(state.copyWith(upcoming: upcoming, past: past));
  }

  /// Before [trip] is put in the list its status belongs to: a trip that list
  /// didn't load from the server must not count towards its next offset.
  void _trackMove(TripEntity trip) {
    final tab = trip.status.isUpcoming
        ? TripHistoryTab.upcoming
        : TripHistoryTab.past;
    for (final other in TripHistoryTab.values) {
      if (other != tab) _paging[other]!.local.remove(trip.id);
    }
    if (!state.trips(tab).any((t) => t.id == trip.id)) {
      _paging[tab]!.local.add(trip.id);
    }
  }

  @override
  void onChange(Change<TripHistoryState> change) {
    super.onChange(change);
    if (!identical(change.currentState.upcoming, change.nextState.upcoming)) {
      _syncLive(change.nextState.upcoming);
    }
  }

  /// A rating or tip result on a past trip, applied in place with no call.
  void _onRated(BookingRating rating) {
    if (isClosed || !state.past.any((t) => t.id == rating.bookingId)) return;
    emit(
      state.copyWith(
        past: [
          for (final t in state.past)
            t.id == rating.bookingId ? TripModel.applyRating(t, rating) : t,
        ],
      ),
    );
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

  /// Applied to the card, which moves to the top of Upcoming (latest updated
  /// first); a finished ride moves to the top of Past. The retained state that arrives on subscribe changes nothing when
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
            upcoming: [next, ...state.upcoming.where((t) => t.id != next.id)],
          ),
        );
      } else {
        _trackMove(next);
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
    await _ratingsSub.cancel();
    await [for (final sub in _live.values) sub.cancel()].wait;
    _live.clear();
    return super.close();
  }

  /// Restores the trips only (no status, paging or error).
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

  /// Stores the first page of each list only.
  @override
  Map<String, dynamic>? toJson(TripHistoryState state) => {
    'upcoming': _firstPage(state.upcoming),
    'past': _firstPage(state.past),
  };

  static List<Map<String, dynamic>> _firstPage(List<TripEntity> trips) => [
    for (final t in trips.take(AppConstants.defaultPageSize))
      TripModel.fromEntity(t).toJson(),
  ];
}

/// One page: its trips, and how many bookings the server sent for it.
typedef _TripPage = ({List<TripEntity> trips, int received});

/// Where a tab's next page starts. The shown list alone isn't enough: trips
/// put in it locally may not be among the loaded pages, and bookings that
/// can't be shown still take a place on the server.
class _Paging {
  /// Trips added locally (new booking, ride just ended), not from a page.
  final Set<String> local = {};

  /// Bookings received but not shown (no date).
  int _hidden = 0;

  void add(_TripPage page) {
    _hidden += page.received - page.trips.length;
    local.removeAll([for (final t in page.trips) t.id]);
  }

  int offset(List<TripEntity> shown) =>
      shown.where((t) => !local.contains(t.id)).length + _hidden;
}
