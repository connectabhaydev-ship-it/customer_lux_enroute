import '../../domain/entities/booking_live_event.dart';
import '../../domain/entities/driver_location_fix.dart';
import '../../domain/repositories/ride_tracking_repository.dart';
import '../data_sources/realtime/ride_tracking_realtime_data_source.dart';

class RideTrackingRepositoryImpl implements RideTrackingRepository {
  RideTrackingRepositoryImpl(this._realtime);

  final RideTrackingRealtimeDataSource _realtime;

  @override
  Stream<BookingLiveEvent> bookingEvents(String bookingId) =>
      _realtime.bookingEvents(bookingId);

  @override
  Stream<DriverLocationFix> driverLocation(String driverId) =>
      _realtime.driverLocation(driverId);

  @override
  bool isLive(String bookingId) => _realtime.isLive(bookingId);
}
