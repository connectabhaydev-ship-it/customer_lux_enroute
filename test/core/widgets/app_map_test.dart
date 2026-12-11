import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/widgets/maps/app_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../support/auth_test_harness.dart';

void main() {
  const from = GeoPoint(30.70, 76.69);
  const to = GeoPoint(30.71, 76.70);

  Future<Marker> show(WidgetTester tester, AppMapMarker marker) async {
    await tester.pumpWidget(authApp(AppMap(markers: [marker])));
    await tester.pumpAndSettle();
    return tester
        .widget<GoogleMap>(find.byType(GoogleMap))
        .markers
        .firstWhere((m) => !m.markerId.value.endsWith('_label'));
  }

  testWidgets('a moved pin is a new marker at the new point', (tester) async {
    AppMapMarker pin(GeoPoint point) =>
        AppMapMarker(point: point, type: AppMapMarkerType.pickup);
    final before = await show(tester, pin(from));
    final after = await show(tester, pin(to));
    expect(after.position, LatLng(to.latitude, to.longitude));
    expect(after.markerId, isNot(before.markerId));
  });

  testWidgets('a moving car keeps its marker', (tester) async {
    AppMapMarker car(GeoPoint point) => AppMapMarker(
      point: point,
      type: AppMapMarkerType.driver,
      motion: AppMapMarkerMotion.follow,
    );
    final before = await show(tester, car(from));
    final after = await show(tester, car(to));
    expect(after.markerId, before.markerId);
  });

  test('the camera fits the route, the pins and the driver', () {
    const driver = GeoPoint(30.60, 76.60);
    const onRoute = GeoPoint(30.705, 76.72);
    final points = AppMap.fitPoints(
      const [
        AppMapMarker(point: from, type: AppMapMarkerType.pickup),
        AppMapMarker(point: to, type: AppMapMarkerType.dropOff),
        AppMapMarker(point: driver, type: AppMapMarkerType.driver),
      ],
      const [from, onRoute, to],
    );
    expect(points, containsAll(const [from, to, driver, onRoute]));
  });
}
