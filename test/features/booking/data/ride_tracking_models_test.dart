import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/realtime_service/realtime_service.dart';
import 'package:customer_lux_enroute/features/booking/data/models/booking_live_event_model.dart';
import 'package:customer_lux_enroute/features/booking/data/models/driver_location_fix_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('booking topic frame: every field', () {
    final event = BookingLiveEventModel.fromJson({
      'eventType': 'statusChanged',
      'bookingId': 'b1',
      'status': 'enRoute',
      'driverStatus': 'accept',
      'driverId': 'd1',
      'destName': 'San Diego Airport',
      'destLocation': {'lat': 32.7338, 'lng': -117.1933},
      'sentAt': 1796712000,
    })!;
    expect(event.type, BookingLiveEventType.statusChanged);
    expect(event.status, BookingStatus.enRoute);
    expect(event.driverStatus, DriverStatus.accept);
    expect(event.driverId, 'd1');
    expect(event.destName, 'San Diego Airport');
    expect(event.destLocation, const GeoPoint(32.7338, -117.1933));
    expect(event.sentAt?.millisecondsSinceEpoch, 1796712000 * 1000);
    expect(event.isFinal, isFalse);
    expect(BookingLiveEventModel.fromJson({'eventType': 'cancelled'}), isNull);
  });

  test('driver location frame: every field', () {
    final fix = DriverLocationFixModel.fromJson({
      'driverId': 'd1',
      'currentLocation': {'lat': 30.7046, 'lng': 76.7179},
      'heading': 87.5,
      'speed': 12.4,
      'accuracy': 8,
      'recordedAt': 1796885000123,
      'bookingId': 'b1',
      'isMock': true,
      'appState': 'background',
    }, driverId: 'topic')!;
    expect(fix.driverId, 'd1');
    expect(fix.point, const GeoPoint(30.7046, 76.7179));
    expect(fix.heading, 87.5);
    expect(fix.speed, 12.4);
    expect(fix.accuracy, 8.0);
    expect(fix.recordedAt?.millisecondsSinceEpoch, 1796885000123);
    expect(fix.bookingId, 'b1');
    expect(fix.isMock, isTrue);
    expect(fix.appState, DriverAppState.background);
    expect(fix.isStopped, isFalse);
  });

  test('driver location frame: optional fields left out', () {
    final fix = DriverLocationFixModel.fromJson({
      'currentLocation': {'lat': 30.7, 'lng': 76.7},
      'recordedAt': 0,
      'bookingId': '',
      'appState': 'asleep',
    }, driverId: 'd1')!;
    expect(fix.driverId, 'd1');
    expect(fix.heading, isNull);
    expect(fix.speed, isNull);
    expect(fix.accuracy, isNull);
    expect(fix.recordedAt, isNull);
    expect(fix.bookingId, isNull);
    expect(fix.isMock, isFalse);
    expect(fix.appState, isNull);
    // Unknown speed counts as moving; about zero is stopped.
    expect(fix.isStopped, isFalse);
    expect(
      DriverLocationFixModel.fromJson({
        'currentLocation': {'lat': 1, 'lng': 1},
        'speed': 0,
      }, driverId: 'd1')!.isStopped,
      isTrue,
    );
    expect(
      DriverLocationFixModel.fromJson({'driverId': 'd1'}, driverId: 'd1'),
      isNull,
    );
  });

  test('driver location frame: recordedAt is ms, sentAt (s) the fallback', () {
    DateTime? at(Map<String, dynamic> extra) =>
        DriverLocationFixModel.fromJson({
          'currentLocation': {'lat': 1, 'lng': 1},
          ...extra,
        }, driverId: 'd1')!.recordedAt;

    expect(
      at({'sentAt': 1796712000}),
      DateTime.fromMillisecondsSinceEpoch(1796712000000),
    );
    expect(
      at({'recordedAt': 1796712000500, 'sentAt': 1}),
      DateTime.fromMillisecondsSinceEpoch(1796712000500),
    );
    expect(at({}), isNull);
  });

  test('booking topic', () {
    expect(const RealtimeTopics('dev').booking('b1'), 'lux/dev/booking/b1');
  });
}
