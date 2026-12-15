import 'dart:async';

import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:customer_lux_enroute/core/utils/geo_utils.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_driver.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_route_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_route_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/in_memory_hydrated_storage.dart';

/// Counts the writes.
class _CountingStorage extends InMemoryHydratedStorage {
  int writes = 0;

  @override
  Future<void> write(String key, dynamic value) {
    writes++;
    return super.write(key, value);
  }
}

const _pickup = GeoPoint(30.01, 76);
const _dropOff = GeoPoint(30.03, 76);
const _moved = GeoPoint(30.05, 76);
const _driver = GeoPoint(30, 76);

/// Straight routes of 11 points; counts the calls.
class _CountingMaps implements BaseMapsService {
  final List<(GeoPoint, GeoPoint)> calls = [];
  bool fails = false;
  bool empty = false;
  bool offline = false;

  /// Holds the answer of the next call back until completed.
  Completer<void>? hold;

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async {
    calls.add((from, to));
    final wait = hold;
    hold = null;
    await wait?.future;
    if (offline) throw const NoConnectionException();
    if (fails) throw const FetchDataException('route');
    if (empty) return DrivingRoute.none;
    return DrivingRoute(
      points: [for (var i = 0; i <= 10; i++) GeoUtils.lerp(from, to, i / 10)],
    );
  }

  @override
  Future<PlaceAddress?> addressAt(GeoPoint point) async => null;

  @override
  Future<List<PlaceSuggestion>> search(String q, {GeoPoint? near}) async =>
      const [];

  @override
  Future<PlaceAddress?> place(String placeId) async => null;
}

TripEntity _trip(
  TripStatus status, {
  int? hours,
  String? driverId,
  GeoPoint pickup = _pickup,
  GeoPoint? dropOff = _dropOff,
}) => TripEntity(
  id: 't1',
  vehicleType: 'Sedan',
  durationMinutes: 10,
  distanceMiles: 5,
  fare: 20,
  currencyCode: 'USD',
  pickupAddress: 'A',
  dropOffAddress: 'B',
  scheduledAt: DateTime(2026, 12, 10),
  status: status,
  pickupPoint: pickup,
  dropOffPoint: dropOff,
  bookedHours: hours,
  driver: driverId == null ? null : BookingDriver(id: driverId),
);

void main() {
  late _CountingStorage storage;
  late _CountingMaps maps;
  late DateTime now;
  late TripRouteCubit cubit;

  setUp(() {
    storage = _CountingStorage();
    HydratedBloc.storage = storage;
    maps = _CountingMaps();
    now = DateTime(2026, 12, 10, 9);
    cubit = TripRouteCubit(tripId: 't1', mapsService: maps, clock: () => now);
  });

  tearDown(() => cubit.close());

  test('to the pickup: one call, then the route shrinks locally', () async {
    final enRoute = _trip(TripStatus.driverEnRoute);
    await cubit.track(enRoute, const GeoPoint(30, 76));
    expect(cubit.state.leg, RouteLeg.toPickup);
    expect(cubit.state.remaining, hasLength(11));

    for (final lat in [30.002, 30.004, 30.006]) {
      await cubit.track(enRoute, GeoPoint(lat, 76));
    }
    expect(maps.calls, [
      (const GeoPoint(30, 76), _pickup),
      (_pickup, _dropOff),
    ]);
    expect(cubit.state.remaining.first.latitude, closeTo(30.006, 1e-9));
    expect(cubit.state.remaining.last, _pickup);
  });

  test(
    'before the pickup the map line runs driver → pickup → drop-off',
    () async {
      await cubit.track(
        _trip(TripStatus.driverAssigned),
        const GeoPoint(30, 76),
      );
      final line = TripRouteState.joined(cubit.state.ahead);
      expect(line, hasLength(22));
      expect(line.first, const GeoPoint(30, 76));
      expect(line.last, _dropOff);

      await cubit.track(_trip(TripStatus.onTrip), const GeoPoint(30.015, 76));
      expect(cubit.state.ahead.$2, isEmpty);
      expect(TripRouteState.joined(cubit.state.ahead).last, _dropOff);
    },
  );

  test('pickup → drop-off once the driver arrives, fetched once', () async {
    await cubit.track(_trip(TripStatus.driverEnRoute), const GeoPoint(30, 76));
    await cubit.track(_trip(TripStatus.driverArrived), _pickup);
    await cubit.track(_trip(TripStatus.onTrip), const GeoPoint(30.015, 76));
    expect(maps.calls, contains((_pickup, _dropOff)));
    expect(maps.calls, hasLength(2));
    expect(cubit.state.leg, RouteLeg.toDropOff);
    expect(cubit.state.remaining.first.latitude, closeTo(30.015, 1e-9));
  });

  test('hourly: no route after the pickup and no call', () async {
    await cubit.track(_trip(TripStatus.onTrip, hours: 3), _pickup);
    expect(cubit.state.leg, isNull);
    expect(cubit.state.remaining, isEmpty);
    expect(maps.calls, isEmpty);
  });

  test('trip details reuse the cached pickup → drop-off route', () async {
    await cubit.load(_pickup, _dropOff);
    await cubit.track(_trip(TripStatus.onTrip), _pickup);
    expect(maps.calls, hasLength(1));
    expect(cubit.state.fullRoute, hasLength(11));
  });

  test('off the line the drawn route stays: no new call', () async {
    final enRoute = _trip(TripStatus.driverEnRoute);
    await cubit.track(enRoute, _driver);
    await cubit.track(enRoute, const GeoPoint(30.002, 76));
    expect(maps.calls, hasLength(2));
    final line = cubit.state;
    for (var i = 1; i <= 20; i++) {
      now = now.add(TrackingConstants.routeRetryDelay);
      await cubit.track(enRoute, GeoPoint(30.005, 76 + i * 0.01));
    }
    expect(maps.calls, hasLength(2));
    expect(identical(cubit.state, line), isTrue);

    // Back on it further ahead: the travelled part is cut off again.
    await cubit.track(enRoute, const GeoPoint(30.006, 76));
    expect(cubit.state.remaining.first.latitude, closeTo(30.006, 1e-9));
    expect(maps.calls, hasLength(2));
  });

  for (final (name, trip, rest) in [
    (
      'only pickup → drop-off is left',
      _trip(TripStatus.driverEnRoute),
      [for (var i = 0; i <= 10; i++) GeoUtils.lerp(_pickup, _dropOff, i / 10)],
    ),
    (
      'no line is left on an hourly trip',
      _trip(TripStatus.driverEnRoute, hours: 3, dropOff: null),
      <GeoPoint>[],
    ),
  ]) {
    test('pickup reached by another road: $name, no call', () async {
      await cubit.track(trip, _driver);
      expect(cubit.state.remaining, isNotEmpty);
      final calls = maps.calls.length;
      // About 77 m east of the pickup, off the line; then moving around.
      for (final fix in const [
        GeoPoint(30.01, 76.0008),
        GeoPoint(30.009, 76),
      ]) {
        await cubit.track(trip, fix);
        expect(TripRouteState.joined(cubit.state.ahead), rest);
      }
      expect(maps.calls, hasLength(calls));
    });
  }

  test('reopened off the cached driver → pickup line: no new call', () async {
    await cubit.track(_trip(TripStatus.driverEnRoute), _driver);
    await cubit.close();

    cubit = TripRouteCubit(tripId: 't1', mapsService: maps, clock: () => now);
    for (var i = 1; i <= 5; i++) {
      await cubit.track(
        _trip(TripStatus.driverEnRoute),
        GeoPoint(29.99, 76 + i * 0.01),
      );
    }
    expect(maps.calls, hasLength(2));
    expect(cubit.state.remaining.first, _driver);
  });

  for (final (name, fail) in [
    ('failed call', (_CountingMaps m) => m.fails = true),
    ('call without a route', (_CountingMaps m) => m.empty = true),
  ]) {
    test('a $name is retried 3 times at most, 60 s apart', () async {
      fail(maps);
      const most = 1 + TrackingConstants.maxRouteRetries;
      final onTrip = _trip(TripStatus.onTrip);
      await cubit.track(onTrip, _pickup);
      now = now.add(
        TrackingConstants.routeRetryDelay - const Duration(seconds: 1),
      );
      await cubit.track(onTrip, _pickup);
      expect(maps.calls, hasLength(1), reason: 'waits before a retry');
      for (var i = 1; i <= 10; i++) {
        now = now.add(TrackingConstants.routeRetryDelay);
        await cubit.track(onTrip, _pickup);
        await cubit.track(onTrip, _pickup);
        expect(maps.calls, hasLength(i < most ? 1 + i : most));
      }

      // A changed end is a new line with its own retries.
      final moved = _trip(TripStatus.onTrip, dropOff: _moved);
      await cubit.track(moved, _pickup);
      expect(maps.calls, hasLength(most + 1));
      now = now.add(TrackingConstants.routeRetryDelay);
      await cubit.track(moved, _pickup);
      expect(maps.calls, hasLength(most + 2));

      // So is a reopened screen.
      await cubit.close();
      cubit = TripRouteCubit(tripId: 't1', mapsService: maps, clock: () => now);
      await cubit.track(moved, _pickup);
      expect(maps.calls, hasLength(most + 3));
    });
  }

  test('a retry that works draws the line, then no more calls', () async {
    maps.fails = true;
    await cubit.track(_trip(TripStatus.onTrip), _pickup);
    maps.fails = false;
    for (var i = 0; i < 5; i++) {
      now = now.add(TrackingConstants.routeRetryDelay);
      await cubit.track(_trip(TripStatus.onTrip), _pickup);
    }
    expect(maps.calls, hasLength(2));
    expect(cubit.state.remaining, hasLength(11));
  });

  test('offline uses up no retries: the line loads once back', () async {
    maps.offline = true;
    for (var i = 0; i < 10; i++) {
      await cubit.track(_trip(TripStatus.onTrip), _pickup);
    }
    expect(cubit.state.remaining, isEmpty);
    maps.offline = false;
    await cubit.track(_trip(TripStatus.onTrip), _pickup);
    expect(cubit.state.remaining, hasLength(11));
    expect(maps.calls, hasLength(11));
  });

  for (final (name, pickup, dropOff) in [
    ('pickup', _moved, _dropOff),
    ('drop-off', _pickup, _moved),
  ]) {
    test('a changed $name: one new call', () async {
      await cubit.track(_trip(TripStatus.onTrip), _pickup);
      final changed = _trip(
        TripStatus.onTrip,
        pickup: pickup,
        dropOff: dropOff,
      );
      for (var i = 0; i < 3; i++) {
        await cubit.track(changed, _pickup);
        await cubit.load(pickup, dropOff);
      }
      expect(maps.calls, [(_pickup, _dropOff), (pickup, dropOff)]);
      expect(cubit.state.fullRoute.first, pickup);
      expect(cubit.state.fullRoute.last, dropOff);
    });

    test('a $name changed during a call: the old answer is dropped', () async {
      final hold = maps.hold = Completer<void>();
      final old = cubit.load(_pickup, _dropOff);
      await cubit.load(pickup, dropOff);
      hold.complete();
      await old;
      expect(maps.calls, hasLength(2));
      expect(cubit.state.fullRoute.first, pickup);
      expect(cubit.state.fullRoute.last, dropOff);
    });
  }

  test('a cached route without its start is not fetched again', () async {
    cubit.emit(
      TripRouteState(
        toDropOff: RouteProgress.start(const [_pickup, _dropOff], to: _dropOff),
      ),
    );
    await cubit.load(_pickup, _dropOff);
    await cubit.track(_trip(TripStatus.onTrip), _pickup);
    expect(maps.calls, isEmpty);
  });

  group('another driver before the pickup', () {
    final first = _trip(TripStatus.driverEnRoute, driverId: 'd1');
    final second = _trip(TripStatus.driverEnRoute, driverId: 'd2');
    const secondAt = GeoPoint(30, 76.1);

    test('one new call, from the new driver', () async {
      await cubit.track(first, _driver);
      for (var i = 0; i < 3; i++) {
        await cubit.track(second, secondAt);
      }
      expect(maps.calls, [
        (_driver, _pickup),
        (_pickup, _dropOff),
        (secondAt, _pickup),
      ]);
      expect(cubit.state.remaining.first, secondAt);
    });

    test('the old line goes at once, the new one waits for a fix', () async {
      await cubit.track(first, _driver);
      await cubit.track(second, null);
      expect(cubit.state.remaining, isEmpty);
      expect(maps.calls, hasLength(2));
      await cubit.track(second, secondAt);
      expect(cubit.state.remaining.first, secondAt);
      expect(maps.calls, hasLength(3));
    });

    test('an answer for the old driver is dropped', () async {
      await cubit.load(_pickup, _dropOff);
      final hold = maps.hold = Completer<void>();
      final old = cubit.track(first, _driver);
      await cubit.track(second, null);
      hold.complete();
      await old;
      expect(cubit.state.remaining, isEmpty);
    });

    test('also noticed on reopening; the same driver is not', () async {
      await cubit.track(first, _driver);
      await cubit.close();
      cubit = TripRouteCubit(tripId: 't1', mapsService: maps, clock: () => now);
      await cubit.track(first, secondAt);
      expect(maps.calls, hasLength(2));
      await cubit.track(second, secondAt);
      expect(maps.calls, hasLength(3));
    });

    test('a route cached without its driver is kept', () async {
      cubit.emit(
        TripRouteState(
          toPickup: RouteProgress.start(const [_driver, _pickup], to: _pickup),
        ),
      );
      await cubit.track(second, secondAt);
      expect(maps.calls, [(_pickup, _dropOff)]);
    });
  });

  test('a finished trip never calls the route API', () async {
    for (final status in [TripStatus.completed, TripStatus.cancelled]) {
      await cubit.track(_trip(status), _pickup);
    }
    expect(maps.calls, isEmpty);
  });

  test('progress alone is not written to the cache', () async {
    final enRoute = _trip(TripStatus.driverEnRoute);
    await cubit.track(enRoute, const GeoPoint(30, 76));
    final writes = storage.writes;
    await cubit.track(enRoute, const GeoPoint(30.004, 76));
    expect(cubit.state.remaining, hasLength(7));
    expect(storage.writes, writes);

    final restored = TripRouteCubit(tripId: 't1', mapsService: maps);
    addTearDown(restored.close);
    await cubit.close();
    expect(restored.state.toPickup?.points, hasLength(11));
  });
}
