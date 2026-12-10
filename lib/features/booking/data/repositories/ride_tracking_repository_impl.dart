import '../../../../core/constants/realtime_constants.dart';
import '../../../../core/utils/geo_utils.dart';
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

  /// Drops fixes not worth showing: invalid ones (`0,0`, out of range), late or out-of-order ones (not newer
  /// than the last shown, e.g. the retained fix again after a reconnect),
  /// inaccurate ones and ones for another booking (the driver moved on).
  /// Mock locations are kept: the backend acts on them.
  @override
  Stream<DriverLocationFix> driverLocation(
    String driverId, {
    required String bookingId,
  }) {
    DateTime? lastShown;
    return _realtime.driverLocation(driverId).where((fix) {
      final otherBooking = fix.bookingId != null && fix.bookingId != bookingId;
      final inaccurate =
          (fix.accuracy ?? 0) > RealtimeConstants.maxFixAccuracyMeters;
      final at = fix.recordedAt;
      final last = lastShown;
      final stale = at != null && last != null && !at.isAfter(last);
      final invalid = !GeoUtils.isValid(fix.point);
      if (invalid || otherBooking || inaccurate || stale) return false;
      if (at != null) lastShown = at;
      return true;
    });
  }

  @override
  bool isLive(String bookingId) => _realtime.isLive(bookingId);
}
