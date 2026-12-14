import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_dispatch.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_entity.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_live_event.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/cancel_trip_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_details_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_history_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/fake_booking_repository.dart';
import '../../../../support/fake_booking_updates_repository.dart';
import '../../../../support/fake_ride_tracking_repository.dart';
import '../../../../support/in_memory_hydrated_storage.dart';

final _at = DateTime(2026, 12, 10, 9);

TripEntity _trip(String id, TripStatus status) => TripEntity(
  id: id,
  vehicleType: 'Sedan',
  durationMinutes: 10,
  distanceMiles: 5,
  fare: 20,
  currencyCode: 'USD',
  pickupAddress: 'A',
  dropOffAddress: 'B',
  scheduledAt: _at,
  status: status,
);

BookingEntity _booking(
  String id,
  BookingStatus status, {
  bool driver = false,
}) => BookingEntity(
  id: id,
  status: status,
  scheduledAt: _at,
  dispatch: BookingDispatch(isDriverAllocated: driver),
);

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  group('TripHistoryCubit on booking topics (MQTT)', () {
    late FakeBookingUpdatesRepository updates;
    late FakeRideTrackingRepository tracking;
    late TripHistoryCubit cubit;

    BookingLiveEvent event(String id, BookingStatus status, {String? driver}) =>
        BookingLiveEvent(
          bookingId: id,
          status: status,
          driverStatus: driver == null ? null : DriverStatus.accept,
          driverId: driver,
        );

    setUp(() {
      updates = FakeBookingUpdatesRepository();
      tracking = FakeRideTrackingRepository();
      cubit = TripHistoryCubit(
        rideTracking: fakeRideTracking(tracking),
        bookingUseCase: BookingUseCase(FakeBookingRepository()),
        bookingUpdates: fakeBookingUpdates(updates),
        initialState: TripHistoryState(
          upcoming: [
            _trip('u1', TripStatus.driverPending),
            _trip('u2', TripStatus.driverPending),
          ],
          past: [_trip('p1', TripStatus.completed)],
        ),
      );
    });

    tearDown(() => cubit.close());

    test('follows the upcoming trips only', () {
      expect(tracking.followedBookings, unorderedEquals(['u1', 'u2']));
    });

    test('a status change moves the card to the top, no call', () {
      tracking.sendEvent(event('u2', BookingStatus.enRoute));
      expect(cubit.state.upcoming.map((t) => (t.id, t.status)), [
        ('u2', TripStatus.driverEnRoute),
        ('u1', TripStatus.driverPending),
      ]);
      expect(updates.refreshed, isEmpty);
    });

    test('a new driver fetches the trip once', () {
      tracking.sendEvent(event('u1', BookingStatus.scheduled, driver: 'd1'));
      expect(cubit.state.upcoming.first.status, TripStatus.driverAssigned);
      expect(updates.refreshed, ['u1']);
    });

    test('the end of the ride moves it to Past and stops following', () async {
      tracking.sendEvent(event('u1', BookingStatus.completed));
      await pumpEventQueue();
      expect(cubit.state.upcoming.map((t) => t.id), ['u2']);
      expect(cubit.state.past.map((t) => t.id), ['u1', 'p1']);
      expect(updates.refreshed, ['u1']);
      expect(tracking.followedBookings, ['u2']);
    });
  });

  group('TripHistoryCubit booking updates (no list reload)', () {
    late FakeBookingUpdatesRepository updates;
    late FakeBookingRepository bookings;
    late TripHistoryCubit cubit;

    setUp(() {
      updates = FakeBookingUpdatesRepository();
      bookings = FakeBookingRepository();
      cubit = TripHistoryCubit(
        rideTracking: fakeRideTracking(),
        bookingUseCase: BookingUseCase(bookings),
        bookingUpdates: fakeBookingUpdates(updates),
        initialState: TripHistoryState(
          upcoming: [
            _trip('u1', TripStatus.driverPending),
            _trip('u2', TripStatus.driverPending),
          ],
          past: [
            _trip('p1', TripStatus.completed),
            _trip('p2', TripStatus.completed),
          ],
        ),
      );
    });

    tearDown(() => cubit.close());

    List<(String, TripStatus)> list(List<TripEntity> trips) => [
      for (final t in trips) (t.id, t.status),
    ];

    test('an updated trip moves to index 0 (latest updated first)', () {
      updates.push(_booking('u2', BookingStatus.scheduled, driver: true));
      expect(list(cubit.state.upcoming), [
        ('u2', TripStatus.driverAssigned),
        ('u1', TripStatus.driverPending),
      ]);
    });

    test('live stages show their own status', () {
      updates.push(_booking('u1', BookingStatus.enRoute));
      expect(cubit.state.upcoming.first.status, TripStatus.driverEnRoute);
      updates.push(_booking('u1', BookingStatus.arrived));
      expect(cubit.state.upcoming.first.status, TripStatus.driverArrived);
      updates.push(_booking('u1', BookingStatus.onTrip));
      expect(cubit.state.upcoming.first.status, TripStatus.onTrip);
      expect(TripStatus.onTrip.canCancel, isFalse);
    });

    test('a finished trip moves to the top of Past', () {
      updates.push(_booking('u1', BookingStatus.completed));
      expect(list(cubit.state.upcoming), [('u2', TripStatus.driverPending)]);
      expect(list(cubit.state.past), [
        ('u1', TripStatus.completed),
        ('p1', TripStatus.completed),
        ('p2', TripStatus.completed),
      ]);
    });

    test('an updated past trip moves to the top (latest updated first)', () {
      updates.push(_booking('p2', BookingStatus.completed));
      expect(cubit.state.past.map((t) => t.id), ['p2', 'p1']);
    });

    test('a cancelled ride leaves Upcoming for the top of Past', () async {
      final cancel = CancelTripCubit(
        bookingUseCase: BookingUseCase(bookings),
        bookingUpdates: fakeBookingUpdates(updates),
      );
      addTearDown(cancel.close);
      await cancel.cancel('u1');
      expect(bookings.cancelled, ['u1']);
      expect(list(cubit.state.upcoming), [('u2', TripStatus.driverPending)]);
      expect(list(cubit.state.past), [
        ('u1', TripStatus.cancelled),
        ('p1', TripStatus.completed),
        ('p2', TripStatus.completed),
      ]);
    });

    test('a trip not shown yet is added at the top', () {
      updates.push(_booking('n1', BookingStatus.scheduled, driver: true));
      expect(cubit.state.upcoming.first.id, 'n1');
      expect(cubit.state.upcoming, hasLength(3));
    });
  });

  group('TripDetailsCubit', () {
    late FakeBookingUpdatesRepository updates;
    late FakeRideTrackingRepository tracking;

    setUp(() {
      updates = FakeBookingUpdatesRepository();
      tracking = FakeRideTrackingRepository();
    });

    TripDetailsCubit details(String id) => TripDetailsCubit(
      tripId: id,
      bookingUpdates: fakeBookingUpdates(updates),
      rideTracking: fakeRideTracking(tracking),
    );

    test('opened with the trip: shown as is, no call', () async {
      final cubit = details('b-1');
      await cubit.open(_trip('b-1', TripStatus.driverPending));
      expect(cubit.state.trip?.status, TripStatus.driverPending);
      expect(updates.refreshed, isEmpty);
      await cubit.close();
    });

    test(
      'opened by id: fetched once; pushes for other trips ignored',
      () async {
        updates.bookings['b-1'] = _booking('b-1', BookingStatus.arrived);
        final cubit = details('b-1');
        await cubit.open();
        expect(updates.refreshed, ['b-1']);
        expect(cubit.state.trip?.status, TripStatus.driverArrived);
        expect(cubit.state.apiStatus, ApiStatus.success);

        updates.push(_booking('other', BookingStatus.completed));
        expect(cubit.state.trip?.id, 'b-1');
        updates.push(_booking('b-1', BookingStatus.onTrip));
        expect(cubit.state.trip?.status, TripStatus.onTrip);
        await cubit.close();
      },
    );

    test('opened by id and not found: error, nothing shown', () async {
      final cubit = details('gone');
      await cubit.open();
      expect(cubit.state.trip, isNull);
      expect(cubit.state.apiStatus, ApiStatus.error);
      expect(cubit.state.errorMessage, isNotNull);
      await cubit.close();
    });
  });

  group('TripHistoryCubit refresh', () {
    late FakeBookingRepository bookings;
    late TripHistoryCubit cubit;
    final upcoming = [_trip('u1', TripStatus.driverPending)];
    final past = [_trip('p1', TripStatus.completed)];

    setUp(() {
      bookings = FakeBookingRepository()
        ..bookings[BookingTimeFilter.presentAndFuture] = [
          _booking('u9', BookingStatus.scheduled),
        ]
        ..bookings[BookingTimeFilter.past] = [
          _booking('p9', BookingStatus.completed),
        ];
      cubit = TripHistoryCubit(
        rideTracking: fakeRideTracking(),
        bookingUseCase: BookingUseCase(bookings),
        bookingUpdates: fakeBookingUpdates(FakeBookingUpdatesRepository()),
        initialState: TripHistoryState(upcoming: upcoming, past: past),
      );
    });

    tearDown(() => cubit.close());

    test('upcoming reloads only upcoming', () async {
      await cubit.refresh(TripHistoryTab.upcoming);
      expect(bookings.bookingCalls, [BookingTimeFilter.presentAndFuture]);
      expect(bookings.bookingSorts[BookingTimeFilter.presentAndFuture], (
        BookingSortBy.updatedDate,
        SortOrder.desc,
      ));
      expect(cubit.state.upcoming.map((t) => t.id), ['u9']);
      expect(cubit.state.past, past);
    });

    test('past reloads only past', () async {
      await cubit.refresh(TripHistoryTab.past);
      expect(bookings.bookingCalls, [BookingTimeFilter.past]);
      // No sortBy: the server lists the most recently finished first.
      expect(bookings.bookingSorts[BookingTimeFilter.past], (null, null));
      expect(cubit.state.past.map((t) => t.id), ['p9']);
      expect(cubit.state.upcoming, upcoming);
    });

    test('load fetches both', () async {
      await cubit.load();
      expect(
        bookings.bookingCalls,
        unorderedEquals([
          BookingTimeFilter.presentAndFuture,
          BookingTimeFilter.past,
        ]),
      );
    });
  });

  group('TripHistoryCubit paging', () {
    late FakeBookingRepository bookings;
    late FakeBookingUpdatesRepository updates;
    late FakeRideTrackingRepository tracking;
    late TripHistoryCubit cubit;
    const tab = TripHistoryTab.upcoming;
    List<String> ids(int from, int to) => [
      for (var i = from; i < to; i++) 'u$i',
    ];

    setUp(() async {
      bookings = FakeBookingRepository()
        ..bookings[BookingTimeFilter.presentAndFuture] = [
          for (final id in ids(0, 25)) _booking(id, BookingStatus.scheduled),
        ];
      updates = FakeBookingUpdatesRepository();
      tracking = FakeRideTrackingRepository();
      cubit = TripHistoryCubit(
        rideTracking: fakeRideTracking(tracking),
        bookingUseCase: BookingUseCase(bookings),
        bookingUpdates: fakeBookingUpdates(updates),
      );
      await cubit.refresh(tab);
    });

    tearDown(() => cubit.close());

    List<String> shown() => [for (final t in cubit.state.upcoming) t.id];

    test('the next page is appended and followed live', () async {
      expect(shown(), ids(0, 20));
      expect(cubit.state.hasMore, {tab});
      await cubit.loadMore(tab);
      expect(bookings.bookingOffsets, [0, 20]);
      expect(shown(), ids(0, 25));
      await pumpEventQueue();
      expect(tracking.followedBookings, unorderedEquals(ids(0, 25)));
      expect(cubit.state.hasMore, isEmpty);
      expect(cubit.state.loadingMore, isEmpty);

      await cubit.loadMore(tab);
      expect(bookings.bookingOffsets, hasLength(2));
    });

    test('a trip added locally does not make the next page skip one', () async {
      updates.push(_booking('new', BookingStatus.scheduled));
      await cubit.loadMore(tab);
      expect(bookings.bookingOffsets.last, 20);
      expect(shown(), ['new', ...ids(0, 25)]);
    });

    test('a trip that ended does not make the next page skip one', () async {
      updates.push(_booking('u0', BookingStatus.completed));
      bookings.bookings[BookingTimeFilter.presentAndFuture]!.removeAt(0);
      await cubit.loadMore(tab);
      expect(bookings.bookingOffsets.last, 19);
      expect(shown(), ids(1, 25));
    });

    test('a failure keeps the list and can be retried', () async {
      bookings.failure = Exception('offline');
      await cubit.loadMore(tab);
      expect(shown(), ids(0, 20));
      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.loadingMore, isEmpty);
      bookings.failure = null;
      await cubit.loadMore(tab);
      expect(shown(), ids(0, 25));
    });

    test('a page that arrives during a refresh is dropped', () async {
      final more = cubit.loadMore(tab);
      final refresh = cubit.refresh(tab);
      await [more, refresh].wait;
      expect(shown(), ids(0, 20));
      expect(cubit.state.hasMore, {tab});
      expect(cubit.state.loadingMore, isEmpty);
    });

    test('only the first page is cached', () async {
      await cubit.loadMore(tab);
      final cached = cubit.fromJson(cubit.toJson(cubit.state)!)!;
      expect(cached.upcoming.map((t) => t.id), ids(0, 20));
    });
  });
}
