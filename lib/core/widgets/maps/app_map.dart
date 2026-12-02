import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../generated/assets.gen.dart';
import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../services/location_service/geo_point.dart';
import '../../services/logger_service/logger_service.dart';

/// A pin on [AppMap]: yellow for the pickup, black for the drop-off.
@immutable
class AppMapMarker {
  const AppMapMarker({required this.point, required this.isPickup});

  final GeoPoint point;
  final bool isPickup;

  @override
  bool operator ==(Object other) =>
      other is AppMapMarker &&
      other.point == point &&
      other.isPickup == isPickup;

  @override
  int get hashCode => Object.hash(point, isPickup);
}

/// The app's map (Google Maps). Shows [markers] and a [route] line and keeps
/// them in view; reports camera moves for a centre-pin picker. Takes and
/// returns [GeoPoint]s, so features never touch the maps package.
///
/// ```dart
/// AppMap(markers: [AppMapMarker(point: p, isPickup: true)], route: path)
/// AppMap(initialTarget: here, onCameraIdle: cubit.cameraIdle) // pin picker
/// ```
class AppMap extends StatefulWidget {
  const AppMap({
    this.initialTarget,
    this.markers = const [],
    this.route = const [],
    this.padding = EdgeInsets.zero,
    this.showMyLocation = false,
    this.onCameraMoveStarted,
    this.onCameraIdle,
    super.key,
  });

  /// Where the camera starts; else the first marker, else a default city.
  final GeoPoint? initialTarget;
  final List<AppMapMarker> markers;
  final List<GeoPoint> route;

  /// Space covered by overlays (a sheet, a header); the map keeps its
  /// content and Google logo clear of it.
  final EdgeInsets padding;

  /// The blue "you are here" dot (needs the location permission).
  final bool showMyLocation;
  final VoidCallback? onCameraMoveStarted;

  /// Camera stopped: the point now under the map centre.
  final ValueChanged<GeoPoint>? onCameraIdle;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  GoogleMapController? _controller;
  late LatLng _center = _latLng(
    widget.initialTarget ??
        (widget.markers.isEmpty
            ? AppConstants.defaultMapCenter
            : widget.markers.first.point),
  );

  static final _pickupIcon = AssetMapBitmap(
    Assets.images.markerYellow.path,
    width: AppSizes.mapMarker,
  );
  static final _dropOffIcon = AssetMapBitmap(
    Assets.images.markerBlack.path,
    width: AppSizes.mapMarker,
  );

  static LatLng _latLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

  @override
  void didUpdateWidget(AppMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final moved =
        !_sameList(oldWidget.markers, widget.markers) ||
        !_sameList(oldWidget.route, widget.route);
    if (moved) _fitContent();
  }

  static bool _sameList<T>(List<T> a, List<T> b) =>
      a.length == b.length &&
      Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Zooms to the route (or the markers). Camera moves can fail before the
  /// map is laid out (e.g. bounds on a zero-size map), so a failure is logged
  /// and the map keeps its initial position instead of crashing.
  Future<void> _fitContent() async {
    try {
      await _moveToContent();
    } on PlatformException catch (e, s) {
      AppLogger.warning(
        'Map camera fit failed',
        tag: 'AppMap',
        error: e,
        stackTrace: s,
      );
    }
  }

  /// One point centres at street zoom; more points fit their bounds.
  Future<void> _moveToContent() async {
    final controller = _controller;
    final points = widget.route.isNotEmpty
        ? widget.route
        : [for (final m in widget.markers) m.point];
    if (controller == null || points.isEmpty) return;
    if (points.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          _latLng(points.first),
          AppConstants.mapStreetZoom,
        ),
      );
      return;
    }
    final lats = points.map((p) => p.latitude);
    final lngs = points.map((p) => p.longitude);
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            lats.reduce((a, b) => a < b ? a : b),
            lngs.reduce((a, b) => a < b ? a : b),
          ),
          northeast: LatLng(
            lats.reduce((a, b) => a > b ? a : b),
            lngs.reduce((a, b) => a > b ? a : b),
          ),
        ),
        AppSpacing.xl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _center,
        zoom: AppConstants.mapStreetZoom,
      ),
      padding: widget.padding,
      myLocationEnabled: widget.showMyLocation,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      markers: {
        for (final m in widget.markers)
          Marker(
            markerId: MarkerId(m.isPickup ? 'pickup' : 'dropOff'),
            position: _latLng(m.point),
            icon: m.isPickup ? _pickupIcon : _dropOffIcon,
          ),
      },
      polylines: {
        if (widget.route.length > 1)
          Polyline(
            polylineId: const PolylineId('route'),
            points: [for (final p in widget.route) _latLng(p)],
            color: context.colors.primary,
            width: AppSizes.mapRouteWidth,
          ),
      },
      onMapCreated: (controller) {
        _controller = controller;
        unawaited(_fitContent());
      },
      onCameraMoveStarted: widget.onCameraMoveStarted,
      onCameraMove: (position) => _center = position.target,
      onCameraIdle: () => widget.onCameraIdle?.call(
        GeoPoint(_center.latitude, _center.longitude),
      ),
    );
  }
}
