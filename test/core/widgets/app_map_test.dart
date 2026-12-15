import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/maps/app_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show GoogleMap;
// Already resolved through google_maps_flutter; only the fake map needs it.
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/auth_test_harness.dart';
import '../../support/fake_google_maps.dart';

void main() {
  late FakeGoogleMaps maps;

  setUp(() => GoogleMapsFlutterPlatform.instance = maps = FakeGoogleMaps());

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

  group('auto refit', skip: !AppConstants.mapAutoRefit, () {
    const delay = AppMotion.mapAutoRefitDelay;
    const map = AppMap(
      markers: [AppMapMarker(point: from, type: AppMapMarkerType.pickup)],
      route: [from, to],
    );

    Future<void> showMap(WidgetTester tester, AppMap map) async {
      await tester.pumpWidget(authApp(Scaffold(body: map)));
      await tester.pump();
      maps.lastMove = null;
    }

    /// The user drags the map: touch, camera move, release.
    Future<void> pan(WidgetTester tester) async {
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(GoogleMap)),
      );
      maps.reportCameraMove();
      await tester.pump();
      await finger.up();
      await tester.pump();
    }

    testWidgets('a map moved away fits again once, after the delay', (
      tester,
    ) async {
      await showMap(tester, map);
      await pan(tester);
      await tester.pump(delay ~/ 2);
      expect(maps.lastMove, isNull);
      await tester.pump(delay ~/ 2);
      await tester.pump();
      expect(maps.lastMove, isA<CameraUpdateNewLatLngBounds>());

      // The refit's own camera move doesn't start another wait.
      maps
        ..lastMove = null
        ..reportCameraMove();
      await tester.pump();
      await tester.pump(delay * 2);
      await tester.pump();
      expect(maps.lastMove, isNull);
    });

    testWidgets('touching the map again restarts the wait', (tester) async {
      await showMap(tester, map);
      await pan(tester);
      await tester.pump(delay ~/ 2);
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(GoogleMap)),
      );
      await tester.pump(delay * 2);
      expect(maps.lastMove, isNull, reason: 'a finger is on the map');
      await finger.up();
      await tester.pump(delay ~/ 2);
      expect(maps.lastMove, isNull);
      await tester.pump(delay ~/ 2);
      await tester.pump();
      expect(maps.lastMove, isNotNull);
    });

    testWidgets('a tap that moves nothing, or a manual refit, leaves no '
        'refit due', (tester) async {
      await showMap(tester, map);
      await tester.tapAt(tester.getCenter(find.byType(GoogleMap)));
      await tester.pump(delay);
      await tester.pump();
      expect(maps.lastMove, isNull);

      await pan(tester);
      await tester.tap(find.byKey(CommonWidgetKeys.mapRecenterButton));
      await tester.pump();
      maps.lastMove = null;
      await tester.pump(delay);
      await tester.pump();
      expect(maps.lastMove, isNull);
    });

    testWidgets('waits for the app to be back on screen', (tester) async {
      await showMap(tester, map);
      await pan(tester);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      // A fling that ends while hidden starts no wait either.
      maps.reportCameraMove();
      await tester.pump(delay * 2);
      expect(maps.lastMove, isNull);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(delay ~/ 2);
      await tester.pump();
      expect(maps.lastMove, isNull, reason: 'the full wait starts again');
      await tester.pump(delay ~/ 2);
      await tester.pump();
      expect(maps.lastMove, isNotNull);
    });

    testWidgets('never on a pin picker', (tester) async {
      await showMap(tester, AppMap(initialTarget: from, onCameraIdle: (_) {}));
      await pan(tester);
      await tester.pump(delay * 2);
      await tester.pump();
      expect(maps.lastMove, isNull);
    });
  });
}
