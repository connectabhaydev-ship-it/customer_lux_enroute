import '../entities/booking_live_event.dart';
import '../entities/driver_location_fix.dart';
import '../repositories/ride_tracking_repository.dart';

/// Follows a ride live: its status / driver / destination, and the driver's
/// position.
class RideTrackingUseCase {
  RideTrackingUseCase(this._repository);

  final RideTrackingRepository _repository;

  Stream<BookingLiveEvent> bookingEvents(String bookingId) =>
      _repository.bookingEvents(bookingId);

  Stream<DriverLocationFix> driverLocation(
    String driverId, {
    required String bookingId,
  }) => _repository.driverLocation(driverId, bookingId: bookingId);

  bool isLive(String bookingId) => _repository.isLive(bookingId);
}
