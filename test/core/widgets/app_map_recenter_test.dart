import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/localization/localization.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// Already resolved through google_maps_flutter; only the fake map needs it.
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_google_maps.dart';

const _pickup = GeoPoint(30.01, 76);
const _dropOff = GeoPoint(30.03, 76);

void main() {
  late FakeGoogleMaps maps;

  setUp(() => GoogleMapsFlutterPlatform.instance = maps = FakeGoogleMaps());

  /// Shows [markers] and [route], re-centers and returns the camera move.
  Future<CameraUpdate?> recenter(
    WidgetTester tester,
    List<AppMapMarker> markers, {
    List<GeoPoint> route = const [],
  }) async {
    final key = GlobalKey<AppMapState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AppMap(key: key, markers: markers, route: route),
        ),
      ),
    );
    await tester.pump();
    maps.lastMove = null;
    await key.currentState!.recenter();
    return maps.lastMove;
  }

  testWidgets('recenter shows the route and a car off it', (tester) async {
    final move = await recenter(
      tester,
      const [
        AppMapMarker(point: _pickup, type: AppMapMarkerType.pickup),
        AppMapMarker(
          point: GeoPoint(29.9, 75.9),
          type: AppMapMarkerType.driver,
          motion: AppMapMarkerMotion.follow,
        ),
      ],
      route: const [_pickup, _dropOff],
    );
    expect(
      (move! as CameraUpdateNewLatLngBounds).bounds,
      LatLngBounds(
        southwest: const LatLng(29.9, 75.9),
        northeast: const LatLng(30.03, 76),
      ),
    );
  });

  testWidgets('recenter on one pin, or the car beside it, keeps street zoom', (
    tester,
  ) async {
    const pin = AppMapMarker(point: _pickup, type: AppMapMarkerType.location);
    const car = AppMapMarker(
      point: GeoPoint(30.0101, 76),
      type: AppMapMarkerType.driver,
      motion: AppMapMarkerMotion.settle,
    );
    for (final markers in [
      [pin],
      [pin, car],
    ]) {
      final move = await recenter(tester, markers);
      expect(
        (move! as CameraUpdateNewLatLngZoom).zoom,
        AppConstants.mapStreetZoom,
      );
    }
  });

  testWidgets('refit button shows by default and fits the content on tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(
          body: AppMap(
            markers: [
              AppMapMarker(point: _pickup, type: AppMapMarkerType.pickup),
            ],
            route: [_pickup, _dropOff],
          ),
        ),
      ),
    );
    await tester.pump();
    maps.lastMove = null;
    await tester.tap(find.byKey(CommonWidgetKeys.mapRecenterButton));
    await tester.pump();
    expect(maps.lastMove, isA<CameraUpdateNewLatLngBounds>());
  });

  testWidgets('showRecenter: false hides the refit button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: AppMap(showRecenter: false)),
      ),
    );
    expect(find.byKey(CommonWidgetKeys.mapRecenterButton), findsNothing);
  });

  testWidgets('recenter with nothing to fit returns to the start', (
    tester,
  ) async {
    final key = GlobalKey<AppMapState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AppMap(key: key, initialTarget: _dropOff),
        ),
      ),
    );
    await tester.pump();
    maps.lastMove = null;
    await key.currentState!.recenter();
    final move = maps.lastMove! as CameraUpdateNewLatLngZoom;
    expect(move.latLng, const LatLng(30.03, 76));
    expect(move.zoom, AppConstants.mapStreetZoom);
  });

  testWidgets('a small map with labelled pins keeps a padding it can hold', (
    tester,
  ) async {
    final key = GlobalKey<AppMapState>();
    const width = 320.0;
    const height = 160.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              height: height,
              child: AppMap(
                key: key,
                markers: const [
                  AppMapMarker(
                    point: _pickup,
                    type: AppMapMarkerType.pickup,
                    label: 'Pickup',
                    detail: 'A long street address that makes a wide chip',
                  ),
                  AppMapMarker(
                    point: _dropOff,
                    type: AppMapMarkerType.dropOff,
                    label: 'Drop-off',
                    detail: 'Another long street address for the chip',
                  ),
                ],
                route: const [_pickup, _dropOff],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    maps.lastMove = null;
    await key.currentState!.recenter();
    final move = maps.lastMove! as CameraUpdateNewLatLngBounds;
    // Both sides together leave at least half the short side for content.
    expect(move.padding * 2, lessThanOrEqualTo(height / 2));
  });
}
