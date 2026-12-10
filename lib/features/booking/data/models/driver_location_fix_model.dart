import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_location_fix.dart';

/// A driver location frame:
///
/// ```json
/// { "driverId": "…", "currentLocation": { "lat": 30.7046, "lng": 76.7179 },
///   "heading": 87.5, "speed": 12.4, "accuracy": 8,
///   "recordedAt": 1796885000123, "bookingId": "…", "isMock": false,
///   "appState": "foreground" }
/// ```
///
/// `heading` (degrees), `speed` (m/s) and `accuracy` (m) are left out when
/// the device doesn't report them. `recordedAt` is epoch **ms**; older
/// retained frames carry `sentAt` (epoch s) instead. `bookingId` is `""`
/// without an active booking.
@immutable
class DriverLocationFixModel extends DriverLocationFix {
  const DriverLocationFixModel({
    required super.driverId,
    required super.point,
    super.heading,
    super.speed,
    super.accuracy,
    super.recordedAt,
    super.bookingId,
    super.isMock,
    super.appState,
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
      heading: JsonUtils.toNum(json['heading'])?.toDouble(),
      speed: JsonUtils.toNum(json['speed'])?.toDouble(),
      accuracy: JsonUtils.toNum(json['accuracy'])?.toDouble(),
      recordedAt:
          JsonUtils.fromEpochMillis(json['recordedAt']) ??
          JsonUtils.fromEpochSeconds(json['sentAt']),
      bookingId: JsonUtils.toText(json['bookingId']),
      isMock: JsonUtils.toBool(json['isMock']),
      appState: DriverAppState.fromApi(JsonUtils.toText(json['appState'])),
    );
  }
}
