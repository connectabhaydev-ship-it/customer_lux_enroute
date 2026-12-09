import '../utils/enum_utils.dart';

/// What changed on a ride, from the server's booking topic
/// (`lux/{env}/booking/{bookingId}`, `eventType`).
enum BookingLiveEventType {
  /// A driver accepted the ride.
  driverAccepted,

  /// The driver dropped the ride (it waits for another one).
  driverReleased,
  statusChanged,
  destinationUpdated,
  cancelled;

  /// The API value, or null when unknown.
  static BookingLiveEventType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (e) => e.name);
}
