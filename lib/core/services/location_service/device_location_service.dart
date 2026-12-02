import 'package:location/location.dart';

import '../../localization/app_l10n.dart';
import '../logger_service/logger_service.dart';
import '../permission_service.dart';
import 'base_location_service.dart';
import 'geo_point.dart';

/// [BaseLocationService] backed by the `location` package (foreground only).
/// A permanently denied permission offers to open the app settings through
/// [PermissionService].
class DeviceLocationService implements BaseLocationService {
  DeviceLocationService(this._permissionService, {Location? location})
    : _location = location ?? Location();

  final PermissionService _permissionService;
  final Location _location;

  static const String _tag = 'Location';

  @override
  Future<GeoPoint?> currentLocation() async {
    try {
      if (!await _location.serviceEnabled() &&
          !await _location.requestService()) {
        return null;
      }
      if (!await _hasPermission()) return null;
      final data = await _location.getLocation();
      return GeoPoint(data.latitude, data.longitude);
    } on Object catch (e, s) {
      AppLogger.warning(
        'Current location failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  Future<bool> _hasPermission() async {
    var status = await _location.hasPermission();
    if (status == PermissionStatus.denied) {
      status = await _location.requestPermission();
    }
    if (status == PermissionStatus.deniedForever) {
      await _permissionService.showOpenSettingsDialog(
        message: appL10n.kLocationPermissionMessage,
      );
    }
    return status == PermissionStatus.granted ||
        status == PermissionStatus.grantedLimited;
  }
}
