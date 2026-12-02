import 'geo_point.dart';

/// The device's position. Resolve with `getIt<BaseLocationService>()`.
abstract interface class BaseLocationService {
  /// Current position, asking for the location permission (and to turn
  /// location on) when needed. Null when the customer says no or it fails.
  Future<GeoPoint?> currentLocation();
}
