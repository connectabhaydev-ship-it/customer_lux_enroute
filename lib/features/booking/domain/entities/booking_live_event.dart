import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';

/// One change to a ride, published by the server on the ride's booking topic
/// (retained while the ride is open, so the current state arrives on
/// subscribe).
@immutable
class BookingLiveEvent {
  const BookingLiveEvent({
    required this.bookingId,
    this.type,
    this.status,
    this.driverStatus,
    this.driverId,
    this.destName,
    this.destLocation,
    this.sentAt,
  });

  final String bookingId;

  /// Null for a type this app doesn't know yet.
  final BookingLiveEventType? type;
  final BookingStatus? status;
  final DriverStatus? driverStatus;

  /// The assigned driver; null or empty when none.
  final String? driverId;
  final String? destName;
  final GeoPoint? destLocation;
  final DateTime? sentAt;

  /// The ride is over: its final details (fare, refund) need a fetch.
  bool get isFinal =>
      type == BookingLiveEventType.cancelled ||
      status == BookingStatus.completed ||
      status == BookingStatus.cancelled ||
      status == BookingStatus.rescheduled;
}
