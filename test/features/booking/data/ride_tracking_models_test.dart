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

  test('driver location frame: position required, id from the topic', () {
    final fix = DriverLocationFixModel.fromJson({
      'currentLocation': {'lat': 30.7, 'lng': 76.7},
      'sentAt': 1796712000,
    }, driverId: 'd1')!;
    expect(fix.driverId, 'd1');
    expect(fix.point, const GeoPoint(30.7, 76.7));
    expect(
      DriverLocationFixModel.fromJson({'driverId': 'd1'}, driverId: 'd1'),
      isNull,
    );
  });

  test('booking topic', () {
    expect(const RealtimeTopics('dev').booking('b1'), 'lux/dev/booking/b1');
  });
}
