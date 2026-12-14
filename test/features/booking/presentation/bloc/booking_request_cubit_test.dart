import 'dart:async';

import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/driving_route.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/booking_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/fake_map_services.dart';

/// Routes answer only when the test completes them, in request order.
class _PendingRoutes extends FakeMapsService {
  final List<Completer<DrivingRoute>> requests = [];

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) {
    final request = Completer<DrivingRoute>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  const pickup = PlaceAddress(
    name: 'A',
    address: 'a',
    point: GeoPoint(30.70, 76.69),
  );
  const dropOff = PlaceAddress(
    name: 'B',
    address: 'b',
    point: GeoPoint(30.73, 76.78),
  );

  BookingRequestCubit cubit() => BookingRequestCubit(
    locationService: FakeLocationService(),
    mapsService: FakeMapsService(),
  );

  test('route is drawn once pickup and drop-off are both set', () async {
    final c = cubit();
    await c.setLocations(pickup, null);
    expect(c.state.route.points, isEmpty);
    await c.setLocations(pickup, dropOff);
    expect(c.state.route.points, [pickup.point, dropOff.point]);
    await c.close();
  });

  test('the draft carries the route\'s drive time and distance', () async {
    final c = cubit();
    await c.setLocations(pickup, dropOff);
    c.setScheduledAt(DateTime(2027));
    final draft = c.state.toDraft()!;
    expect(draft.durationMinutes, 12);
    expect(draft.distanceMiles, closeTo(2, 0.001));
    await c.close();
  });

  test('current-location pickup + chosen drop-off draws the route', () async {
    final c = cubit();
    await c.locatePickup();
    expect(c.state.locatingPickup, isFalse);
    await c.setLocations(c.state.pickup!, dropOff);
    expect(c.state.route.points, hasLength(2));
    await c.close();
  });

  test('a drop-off given on open is kept and the route is drawn', () async {
    final c = cubit();
    await c.start(dropOff: dropOff);
    expect(c.state.dropOff, dropOff);
    expect(c.state.pickup, isNotNull);
    expect(c.state.route.points, [c.state.pickup!.point, dropOff.point]);
    await c.close();
  });

  test('pickup stays empty without an address, so there is no draft', () async {
    final c = BookingRequestCubit(
      locationService: FakeLocationService(),
      mapsService: FakeMapsService(hasAddress: false),
    );
    await c.start(dropOff: dropOff);
    c.setScheduledAt(DateTime(2026, 12, 20, 9));
    expect(c.state.pickup, isNull);
    expect(c.state.locatingPickup, isFalse);
    expect(c.state.toDraft(), isNull);
    await c.setLocations(pickup, dropOff);
    expect(c.state.toDraft(), isNotNull);
    await c.close();
  });

  test('hourly rides have no route', () async {
    final c = cubit();
    await c.setLocations(pickup, dropOff);
    await c.setType(BookingType.hourly);
    expect(c.state.route.points, isEmpty);
    await c.close();
  });

  group('changing a place', () {
    const other = PlaceAddress(
      name: 'C',
      address: 'c',
      point: GeoPoint(30.65, 76.80),
    );

    for (final (name, from, to) in [
      ('pickup', other, dropOff),
      ('drop-off', pickup, other),
    ]) {
      test('$name clears the old route until the new one loads', () async {
        final maps = _PendingRoutes();
        final c = BookingRequestCubit(
          locationService: FakeLocationService(),
          mapsService: maps,
        );
        final first = c.setLocations(pickup, dropOff);
        maps.requests[0].complete(
          DrivingRoute(points: [pickup.point, dropOff.point]),
        );
        await first;
        final second = c.setLocations(from, to);
        expect(c.state.route.points, isEmpty);
        maps.requests[1].complete(DrivingRoute(points: [from.point, to.point]));
        await second;
        expect(c.state.route.points, [from.point, to.point]);
        await c.close();
      });
    }

    test('a late failure of the old route keeps the new one', () async {
      final maps = _PendingRoutes();
      final c = BookingRequestCubit(
        locationService: FakeLocationService(),
        mapsService: maps,
      );
      final first = c.setLocations(pickup, dropOff);
      final second = c.setLocations(other, dropOff);
      maps.requests[1].complete(
        DrivingRoute(points: [other.point, dropOff.point]),
      );
      await second;
      maps.requests[0].completeError(Exception('timeout'));
      await first;
      expect(c.state.route.points, [other.point, dropOff.point]);
      await c.close();
    });
  });
}
