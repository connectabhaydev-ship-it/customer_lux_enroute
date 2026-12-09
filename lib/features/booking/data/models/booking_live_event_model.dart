import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/booking_live_event.dart';

/// A booking topic frame: `{ eventType, bookingId, status, driverStatus,
/// driverId, destName, destLocation: {lat, lng}, sentAt }` (epoch seconds).
@immutable
class BookingLiveEventModel extends BookingLiveEvent {
  const BookingLiveEventModel({
    required super.bookingId,
    super.type,
    super.status,
    super.driverStatus,
    super.driverId,
    super.destName,
    super.destLocation,
    super.sentAt,
  });

  /// Null when the frame has no booking id.
  static BookingLiveEventModel? fromJson(Map<String, dynamic> json) {
    final bookingId = JsonUtils.toText(json['bookingId']);
    if (bookingId == null || bookingId.isEmpty) return null;
    return BookingLiveEventModel(
      bookingId: bookingId,
      type: BookingLiveEventType.fromApi(JsonUtils.toText(json['eventType'])),
      status: BookingStatus.fromApi(JsonUtils.toText(json['status'])),
      driverStatus: DriverStatus.fromApi(
        JsonUtils.toText(json['driverStatus']),
      ),
      driverId: JsonUtils.toText(json['driverId']),
      destName: JsonUtils.toText(json['destName']),
      destLocation: GeoPoint.fromLatLng(json['destLocation']),
      sentAt: JsonUtils.fromEpochSeconds(json['sentAt']),
    );
  }
}
