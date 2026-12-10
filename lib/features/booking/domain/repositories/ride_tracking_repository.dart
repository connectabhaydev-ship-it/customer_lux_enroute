import '../entities/booking_live_event.dart';
import '../entities/driver_location_fix.dart';

/// A ride followed live (MQTT): no polling, no REST. Each stream is
/// subscribed while listened to.
abstract class RideTrackingRepository {
  /// Changes to [bookingId] (status, driver, destination); the current state
  /// arrives first.
  Stream<BookingLiveEvent> bookingEvents(String bookingId);

  /// Positions of [driverId] on [bookingId]'s ride; the last known one
  /// arrives first. Out-of-order, inaccurate and other-booking fixes are
  /// left out.
  Stream<DriverLocationFix> driverLocation(
    String driverId, {
    required String bookingId,
  });

  /// True while [bookingId] is followed on a connected broker: its changes
  /// arrive live, so nothing needs fetching.
  bool isLive(String bookingId);
}
