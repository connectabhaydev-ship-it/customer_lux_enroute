import 'package:meta/meta.dart';

import '../../../../core/services/location_service/geo_point.dart';

/// A driver's position from their location topic
/// (`lux/{env}/driverLocation/{driverId}`).
@immutable
class DriverLocationFix {
  const DriverLocationFix({
    required this.driverId,
    required this.point,
    this.sentAt,
  });

  final String driverId;
  final GeoPoint point;

  /// Device time of the fix; tells a fresh fix from an old retained one.
  final DateTime? sentAt;
}
