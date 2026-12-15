import 'dart:async';

import 'package:flutter/services.dart';
// Already resolved through google_maps_flutter; only this fake needs it.
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

/// A map with no native view: records camera moves and marker updates.
class FakeGoogleMaps extends GoogleMapsFlutterPlatform {
  int cameraMoves = 0;
  CameraUpdate? lastMove;
  final List<MarkerUpdates> markerUpdates = [];
  final List<PolylineUpdates> polylineUpdates = [];
  final Set<int> _created = {};
  final _cameraMove = StreamController<CameraMoveEvent>.broadcast();
  final _cameraIdle = StreamController<CameraIdleEvent>.broadcast();

  /// The native camera moves (by a gesture or the app) and stops.
  void reportCameraMove() {
    final mapId = _created.last;
    _cameraMove.add(
      CameraMoveEvent(mapId, const CameraPosition(target: LatLng(31, 77))),
    );
    _cameraIdle.add(CameraIdleEvent(mapId));
  }

  @override
  Future<void> init(int mapId) async {}

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    // Built on every rebuild; the native view is created once.
    if (_created.add(creationId)) {
      scheduleMicrotask(() => onPlatformViewCreated(creationId));
    }
    return const SizedBox.expand();
  }

  @override
  Future<void> updateMapConfiguration(
    MapConfiguration configuration, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateMarkers(
    MarkerUpdates markerUpdates, {
    required int mapId,
  }) async => this.markerUpdates.add(markerUpdates);

  @override
  Future<void> updatePolylines(
    PolylineUpdates polylineUpdates, {
    required int mapId,
  }) async => this.polylineUpdates.add(polylineUpdates);

  @override
  Future<void> updatePolygons(PolygonUpdates u, {required int mapId}) async {}

  @override
  Future<void> updateCircles(CircleUpdates u, {required int mapId}) async {}

  @override
  Future<void> updateHeatmaps(HeatmapUpdates u, {required int mapId}) async {}

  @override
  Future<void> updateClusterManagers(
    ClusterManagerUpdates u, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateGroundOverlays(
    GroundOverlayUpdates u, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateTileOverlays({
    required Set<TileOverlay> newTileOverlays,
    required int mapId,
  }) async {}

  @override
  Future<void> animateCamera(CameraUpdate u, {required int mapId}) async =>
      _moved(u);

  @override
  Future<void> animateCameraWithConfiguration(
    CameraUpdate u,
    CameraUpdateAnimationConfiguration c, {
    required int mapId,
  }) async => _moved(u);

  @override
  Future<void> moveCamera(CameraUpdate u, {required int mapId}) async =>
      _moved(u);

  void _moved(CameraUpdate update) {
    cameraMoves++;
    lastMove = update;
  }

  @override
  void dispose({required int mapId}) {}

  @override
  Stream<CameraMoveStartedEvent> onCameraMoveStarted({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) =>
      _cameraMove.stream.where((e) => e.mapId == mapId);
  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) =>
      _cameraIdle.stream.where((e) => e.mapId == mapId);
  @override
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PointOfInterestTapEvent> onPointOfInterestTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MapTapEvent> onTap({required int mapId}) => const Stream.empty();
  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) =>
      const Stream.empty();
}
