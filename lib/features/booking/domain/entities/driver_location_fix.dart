import 'package:meta/meta.dart';

import '../../../../core/constants/realtime_constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';

/// A driver's position from their location topic
/// (`lux/{env}/driverLocation/{driverId}`).
@immutable
class DriverLocationFix {
  const DriverLocationFix({
    required this.driverId,
    required this.point,
    this.heading,
    this.speed,
    this.accuracy,
    this.recordedAt,
    this.bookingId,
    this.isMock = false,
    this.appState,
  });

  final String driverId;
  final GeoPoint point;

  /// Direction of travel in degrees (0–360); null when the device doesn't
  /// report it.
  final double? heading;

  /// Metres per second; null when not reported.
  final double? speed;

  /// Horizontal accuracy in metres; null when not reported.
  final double? accuracy;

  /// When the phone took the reading; orders fixes and tells a fresh one
  /// from an old retained one.
  final DateTime? recordedAt;

  /// The driver's active booking; null when they have none.
  final String? bookingId;

  /// Android reported a fake location. Parsed only: the backend acts on it.
  final bool isMock;

  /// Driver app open or in the background; null when unknown.
  final DriverAppState? appState;

  /// This fix facing [heading] (null: keep the car's last heading).
  DriverLocationFix withHeading(double? heading) => DriverLocationFix(
    driverId: driverId,
    point: point,
    heading: heading,
    speed: speed,
    accuracy: accuracy,
    recordedAt: recordedAt,
    bookingId: bookingId,
    isMock: isMock,
    appState: appState,
  );

  /// Standing still (speed reported and about zero). An unknown speed
  /// counts as moving.
  bool get isStopped =>
      (speed ?? double.infinity) <=
      RealtimeConstants.stoppedSpeedMetersPerSecond;
}
