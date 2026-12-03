import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/booking_request_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/fake_map_services.dart';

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
    expect(c.state.route, isEmpty);
    await c.setLocations(pickup, dropOff);
    expect(c.state.route, [pickup.point, dropOff.point]);
    await c.close();
  });

  test('current-location pickup + chosen drop-off draws the route', () async {
    final c = cubit();
    await c.locatePickup();
    expect(c.state.locatingPickup, isFalse);
    await c.setLocations(c.state.pickup!, dropOff);
    expect(c.state.route, hasLength(2));
    await c.close();
  });

  test('a drop-off given on open is kept and the route is drawn', () async {
    final c = cubit();
    await c.start(dropOff: dropOff);
    expect(c.state.dropOff, dropOff);
    expect(c.state.pickup, isNotNull);
    expect(c.state.route, [c.state.pickup!.point, dropOff.point]);
    await c.close();
  });

  test('hourly rides have no route', () async {
    final c = cubit();
    await c.setLocations(pickup, dropOff);
    await c.setType(BookingType.hourly);
    expect(c.state.route, isEmpty);
    await c.close();
  });
}
