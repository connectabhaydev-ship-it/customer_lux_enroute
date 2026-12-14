import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:customer_lux_enroute/core/utils/geo_utils.dart';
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

/// Straight routes of 11 points; counts the calls.
class _CountingMaps implements BaseMapsService {
  final List<(GeoPoint, GeoPoint)> calls = [];

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async {
    calls.add((from, to));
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

TripEntity _trip(TripStatus status, {int? hours}) => TripEntity(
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
  pickupPoint: _pickup,
  dropOffPoint: _dropOff,
  bookedHours: hours,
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

  test('off route: reroutes once, then waits for the cooldown', () async {
    final onTrip = _trip(TripStatus.onTrip);
    await cubit.track(onTrip, _pickup);
    const away = GeoPoint(30.02, 76.01);
    Future<void> offRoute() async {
      for (var i = 0; i < TrackingConstants.offRouteFixes; i++) {
        await cubit.track(onTrip, away);
      }
    }

    await offRoute();
    expect(maps.calls.last, (away, _dropOff));
    expect(maps.calls, hasLength(2));

    const further = GeoPoint(30.02, 76.02);
    for (var i = 0; i < TrackingConstants.offRouteFixes + 1; i++) {
      await cubit.track(onTrip, further);
    }
    expect(maps.calls, hasLength(2));

    now = now.add(TrackingConstants.rerouteCooldown);
    await cubit.track(onTrip, further);
    expect(maps.calls, hasLength(3));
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
