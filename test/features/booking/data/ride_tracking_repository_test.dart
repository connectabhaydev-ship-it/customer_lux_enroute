import 'dart:async';

import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/features/booking/data/data_sources/realtime/ride_tracking_realtime_data_source.dart';
import 'package:customer_lux_enroute/features/booking/data/models/booking_live_event_model.dart';
import 'package:customer_lux_enroute/features/booking/data/models/driver_location_fix_model.dart';
import 'package:customer_lux_enroute/features/booking/data/repositories/ride_tracking_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

/// Driver fixes on demand via [send].
class _FakeRealtime implements RideTrackingRealtimeDataSource {
  final _fixes = StreamController<DriverLocationFixModel>.broadcast(sync: true);

  void send(DriverLocationFixModel fix) => _fixes.add(fix);

  @override
  Stream<DriverLocationFixModel> driverLocation(String driverId) =>
      _fixes.stream;

  @override
  Stream<BookingLiveEventModel> bookingEvents(String bookingId) =>
      const Stream.empty();

  @override
  bool isLive(String bookingId) => false;
}

DriverLocationFixModel _fix(
  int second, {
  double? accuracy,
  String? bookingId,
  bool isMock = false,
}) => DriverLocationFixModel(
  driverId: 'd1',
  point: GeoPoint(second.toDouble(), 0),
  recordedAt: DateTime.fromMillisecondsSinceEpoch(second * 1000),
  accuracy: accuracy,
  bookingId: bookingId,
  isMock: isMock,
);

void main() {
  late _FakeRealtime realtime;
  late List<double> shown;
  late StreamSubscription<Object?> sub;

  setUp(() {
    realtime = _FakeRealtime();
    shown = [];
    sub = RideTrackingRepositoryImpl(realtime)
        .driverLocation('d1', bookingId: 'b1')
        .listen((f) => shown.add(f.point.latitude));
  });

  tearDown(() => sub.cancel());

  test('drops late and out-of-order fixes', () {
    realtime
      ..send(_fix(10))
      ..send(_fix(10)) // the retained fix again
      ..send(_fix(8))
      ..send(_fix(12));
    expect(shown, [10, 12]);
  });

  test('drops fixes less accurate than the limit', () {
    realtime
      ..send(_fix(1, accuracy: 50))
      ..send(_fix(2, accuracy: 51))
      ..send(_fix(3));
    expect(shown, [1, 3]);
  });

  test('drops fixes for another booking; keeps mock ones', () {
    realtime
      ..send(_fix(1, bookingId: 'b1'))
      ..send(_fix(2, bookingId: 'b2'))
      ..send(_fix(3))
      ..send(_fix(4, isMock: true));
    expect(shown, [1, 3, 4]);
  });
}
