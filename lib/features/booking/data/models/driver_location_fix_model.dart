import 'package:meta/meta.dart';

import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_location_fix.dart';

/// A driver location frame: `{ driverId, currentLocation: {lat, lng},
/// sentAt }` (epoch seconds).
@immutable
class DriverLocationFixModel extends DriverLocationFix {
  const DriverLocationFixModel({
    required super.driverId,
    required super.point,
    super.sentAt,
  });

  /// Null without a position. [driverId] comes from the topic when the frame
  /// lacks it.
  static DriverLocationFixModel? fromJson(
    Map<String, dynamic> json, {
    required String driverId,
  }) {
    final point = GeoPoint.fromLatLng(json['currentLocation']);
    if (point == null) return null;
    return DriverLocationFixModel(
      driverId: JsonUtils.toText(json['driverId']) ?? driverId,
      point: point,
      sentAt: JsonUtils.fromEpochSeconds(json['sentAt']),
    );
  }
}
