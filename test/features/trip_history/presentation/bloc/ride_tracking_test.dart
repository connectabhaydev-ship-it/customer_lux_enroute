import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_driver.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_live_event.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/driver_location_fix.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/driver_location_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_details_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/fake_booking_updates_repository.dart';
import '../../../../support/fake_ride_tracking_repository.dart';
import '../../../../support/in_memory_hydrated_storage.dart';

final _at = DateTime(2026, 12, 9, 10);

TripEntity _trip(TripStatus status, {String? driverId}) => TripEntity(
  id: 'b1',
  vehicleType: 'Sedan',
  durationMinutes: 10,
  distanceMiles: 5,
  fare: 20,
  currencyCode: 'USD',
  pickupAddress: 'A',
  dropOffAddress: 'B',
  scheduledAt: _at,
  status: status,
  driver: driverId == null ? null : BookingDriver(id: driverId),
);

BookingLiveEvent _event(
  BookingStatus status, {
  String driverId = 'd1',
  BookingLiveEventType type = BookingLiveEventType.statusChanged,
  String? destName,
  GeoPoint? destLocation,
}) => BookingLiveEvent(
  bookingId: 'b1',
  type: type,
  status: status,
  driverStatus: DriverStatus.accept,
  driverId: driverId,
  destName: destName,
  destLocation: destLocation,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  group('TripDetailsCubit on the booking topic', () {
    late FakeBookingUpdatesRepository updates;
    late FakeRideTrackingRepository tracking;
    late TripDetailsCubit cubit;

    setUp(() {
      updates = FakeBookingUpdatesRepository();
      tracking = FakeRideTrackingRepository();
      cubit = TripDetailsCubit(
        tripId: 'b1',
        bookingUpdates: fakeBookingUpdates(updates),
        rideTracking: fakeRideTracking(tracking),
      );
    });

    tearDown(() => cubit.close());

    test(
      'follows an upcoming trip; a status change is applied, no call',
      () async {
        await cubit.open(_trip(TripStatus.driverAssigned, driverId: 'd1'));
        expect(tracking.followedBookings, ['b1']);

        tracking.sendEvent(_event(BookingStatus.enRoute));
        expect(cubit.state.trip?.status, TripStatus.driverEnRoute);
        expect(updates.refreshed, isEmpty);
      },
    );

    test('the retained state matching the trip changes nothing', () async {
      final trip = _trip(TripStatus.driverAssigned, driverId: 'd1');
      await cubit.open(trip);
      tracking.sendEvent(_event(BookingStatus.scheduled));
      expect(cubit.state.trip, trip);
      expect(updates.refreshed, isEmpty);
    });

    test('a new destination is applied', () async {
      await cubit.open(_trip(TripStatus.onTrip, driverId: 'd1'));
      tracking.sendEvent(
        _event(
          BookingStatus.onTrip,
          type: BookingLiveEventType.destinationUpdated,
          destName: 'Airport',
          destLocation: const GeoPoint(1, 2),
        ),
      );
      expect(cubit.state.trip?.dropOffAddress, 'Airport');
      expect(cubit.state.trip?.dropOffPoint, const GeoPoint(1, 2));
    });

    test('a new driver fetches the trip once (driver details)', () async {
      await cubit.open(_trip(TripStatus.driverPending));
      tracking.sendEvent(_event(BookingStatus.scheduled, driverId: 'd2'));
      expect(cubit.state.trip?.status, TripStatus.driverAssigned);
      expect(updates.refreshed, ['b1']);
    });

    test('the end of the ride fetches it and stops following', () async {
      await cubit.open(_trip(TripStatus.onTrip, driverId: 'd1'));
      tracking.sendEvent(_event(BookingStatus.completed));
      await pumpEventQueue();
      expect(cubit.state.trip?.status, TripStatus.completed);
      expect(updates.refreshed, ['b1']);
      expect(tracking.followedBookings, isEmpty);
    });

    test('a past trip is not followed', () async {
      await cubit.open(_trip(TripStatus.completed, driverId: 'd1'));
      expect(tracking.followedBookings, isEmpty);
    });
  });

  group('TripDetailsCubit polling on Active Ride', () {
    const tick = Duration(milliseconds: 5);
    late FakeBookingUpdatesRepository updates;
    late FakeRideTrackingRepository tracking;
    late TripDetailsCubit cubit;

    setUp(() {
      updates = FakeBookingUpdatesRepository();
      tracking = FakeRideTrackingRepository();
      cubit = TripDetailsCubit(
        tripId: 'b1',
        bookingUpdates: fakeBookingUpdates(updates),
        rideTracking: fakeRideTracking(tracking),
        pollInterval: tick,
      );
    });

    tearDown(() => cubit.close());

    Future<void> ticks(int n) => Future<void>.delayed(tick * n + tick ~/ 2);

    test('MQTT down, driver en route: fetches each tick', () async {
      await cubit.open(_trip(TripStatus.driverEnRoute, driverId: 'd1'));
      cubit.pollWhileOffline();
      await ticks(3);
      expect(updates.refreshed.length, greaterThanOrEqualTo(2));
    });

    test('MQTT live for the booking: no calls', () async {
      tracking.liveBookings.add('b1');
      await cubit.open(_trip(TripStatus.onTrip, driverId: 'd1'));
      cubit.pollWhileOffline();
      await ticks(3);
      expect(updates.refreshed, isEmpty);
    });

    test('driver not on the way yet: no calls', () async {
      await cubit.open(_trip(TripStatus.driverAssigned, driverId: 'd1'));
      cubit.pollWhileOffline();
      await ticks(3);
      expect(updates.refreshed, isEmpty);
    });

    test('a finished ride stops polling', () async {
      await cubit.open(_trip(TripStatus.completed, driverId: 'd1'));
      cubit.pollWhileOffline();
      await ticks(3);
      expect(updates.refreshed, isEmpty);
    });
  });

  group('DriverLocationCubit', () {
    late FakeRideTrackingRepository tracking;
    late DriverLocationCubit cubit;

    setUp(() {
      tracking = FakeRideTrackingRepository();
      cubit = DriverLocationCubit(rideTracking: fakeRideTracking(tracking));
    });

    tearDown(() => cubit.close());

    test('shows the followed driver only; switching clears it', () async {
      cubit.follow('d1', bookingId: 'b1');
      await pumpEventQueue();
      tracking
        ..sendFix(
          const DriverLocationFix(driverId: 'd1', point: GeoPoint(1, 1)),
        )
        ..sendFix(
          const DriverLocationFix(driverId: 'd2', point: GeoPoint(2, 2)),
        );
      expect(cubit.state?.point, const GeoPoint(1, 1));

      cubit.follow('d2', bookingId: 'b1');
      await pumpEventQueue();
      expect(cubit.state, isNull);
      expect(tracking.followedDrivers, ['d2']);

      cubit.follow(null, bookingId: 'b1');
      await pumpEventQueue();
      expect(tracking.followedDrivers, isEmpty);
    });

    test('drops GPS jitter; faces the way the car moved', () async {
      cubit.follow('d1', bookingId: 'b1');
      await pumpEventQueue();
      tracking
        ..sendFix(
          const DriverLocationFix(driverId: 'd1', point: GeoPoint(30, 76)),
        )
        ..sendFix(
          const DriverLocationFix(
            driverId: 'd1',
            point: GeoPoint(30.00001, 76),
          ),
        );
      expect(cubit.state?.point, const GeoPoint(30, 76));

      tracking.sendFix(
        const DriverLocationFix(driverId: 'd1', point: GeoPoint(30, 76.001)),
      );
      expect(cubit.state?.heading, closeTo(90, 0.1));

      tracking.sendFix(
        const DriverLocationFix(
          driverId: 'd1',
          point: GeoPoint(30.001, 76.001),
          heading: 10,
          speed: 0,
        ),
      );
      expect(cubit.state?.heading, isNull, reason: 'stopped: keep the last');
    });
  });
}
