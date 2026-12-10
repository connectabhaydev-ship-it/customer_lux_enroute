import 'dart:async';

import 'package:customer_lux_enroute/features/booking/domain/entities/booking_live_event.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/driver_location_fix.dart';
import 'package:customer_lux_enroute/features/booking/domain/repositories/ride_tracking_repository.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/ride_tracking_use_case.dart';

/// Live ride frames on demand: [sendEvent] / [sendFix] deliver one as if it
/// came from the broker. [followedBookings] / [followedDrivers] record what
/// is listened to right now.
class FakeRideTrackingRepository implements RideTrackingRepository {
  final StreamController<BookingLiveEvent> _events =
      StreamController<BookingLiveEvent>.broadcast(sync: true);
  final StreamController<DriverLocationFix> _fixes =
      StreamController<DriverLocationFix>.broadcast(sync: true);

  final List<String> followedBookings = [];
  final List<String> followedDrivers = [];

  /// Bookings that count as live on a connected broker.
  final Set<String> liveBookings = {};

  @override
  bool isLive(String bookingId) => liveBookings.contains(bookingId);

  @override
  Stream<BookingLiveEvent> bookingEvents(String bookingId) => _tracked(
    _events.stream,
    bookingId,
    followedBookings,
  ).where((e) => e.bookingId == bookingId);

  @override
  Stream<DriverLocationFix> driverLocation(
    String driverId, {
    required String bookingId,
  }) => _tracked(
    _fixes.stream,
    driverId,
    followedDrivers,
  ).where((f) => f.driverId == driverId);

  void sendEvent(BookingLiveEvent event) => _events.add(event);

  void sendFix(DriverLocationFix fix) => _fixes.add(fix);

  Stream<T> _tracked<T>(
    Stream<T> source,
    String id,
    List<String> followed,
  ) async* {
    followed.add(id);
    try {
      yield* source;
    } finally {
      followed.remove(id);
    }
  }
}

/// A [RideTrackingUseCase] over [repository] (a fresh fake by default).
RideTrackingUseCase fakeRideTracking([
  FakeRideTrackingRepository? repository,
]) => RideTrackingUseCase(repository ?? FakeRideTrackingRepository());
