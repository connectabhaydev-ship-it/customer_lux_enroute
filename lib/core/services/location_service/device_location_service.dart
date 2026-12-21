import 'package:location/location.dart';

import '../../../generated/assets.gen.dart';
import '../../enums/app_permission.dart';
import '../../localization/app_l10n.dart';
import '../../widgets/universal_image.dart';
import '../logger_service/logger_service.dart';
import '../permission_service.dart';
import 'base_location_service.dart';
import 'geo_point.dart';

/// [BaseLocationService] backed by the `location` package (foreground only).
/// Explains why before the system prompt; a permanently denied permission
/// offers to open the app settings, both through [PermissionService].
class DeviceLocationService implements BaseLocationService {
  DeviceLocationService(this._permissionService, {Location? location})
    : _location = location ?? Location();

  final PermissionService _permissionService;
  final Location _location;

  static const String _tag = 'Location';

  /// The open request, shared by concurrent callers (dashboard + map).
  Future<bool>? _permissionRequest;

  /// The last position read, shared by every screen (in memory only).
  GeoPoint? _last;

  @override
  Future<GeoPoint?> currentLocation() async {
    try {
      if (!await requestPermission()) return null;
      final data = await _location.getLocation();
      return _last = GeoPoint(data.latitude, data.longitude);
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

  @override
  Future<GeoPoint?> lastKnownLocation() async =>
      _last ?? await currentLocation();

  @override
  GeoPoint? get cachedLocation => _last;

  @override
  Future<bool> requestPermission() => _permissionRequest ??= _requestAccess()
      .whenComplete(() => _permissionRequest = null);

  Future<bool> _requestAccess() async {
    try {
      if (!await _location.serviceEnabled() &&
          !await _location.requestService()) {
        return false;
      }
      return await _hasPermission();
    } on Object catch (e, s) {
      AppLogger.warning(
        'Location permission failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  Future<bool> _hasPermission() async {
    var status = await _location.hasPermission();
    if (status == PermissionStatus.denied) {
      // Why first, then the system prompt. Refused: no settings dialog on top.
      await _permissionService.explain(
        icon: UniversalImage(path: Assets.svgs.locationPin.path),
        title: AppPermission.location.title(appL10n),
        message: AppPermission.location.message(appL10n),
      );
      status = await _location.requestPermission();
    } else if (status == PermissionStatus.deniedForever &&
        await _permissionService.showOpenSettingsDialog(
          title: AppPermission.location.title(appL10n),
          message: AppPermission.location.settingsMessage(appL10n),
        )) {
      // Back from the settings: use what the customer chose there.
      status = await _location.hasPermission();
    }
    return status == PermissionStatus.granted ||
        status == PermissionStatus.grantedLimited;
  }
}
