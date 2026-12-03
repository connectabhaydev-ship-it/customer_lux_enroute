import 'dart:convert';

import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/notification_service/notification_service.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/trip_history_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PushNotificationModel', () {
    test('reads the API notification fields from FCM data', () {
      final push = PushNotificationModel.fromData(const {
        'notificationId': 'n-1',
        'bookingId': 'b-9',
        'type': 'driver_arrived',
        'title': 'Driver assigned',
        'message': 'Your driver is on the way',
      }, messageId: 'fcm-1');
      expect(push.id, 'n-1');
      expect(push.bookingId, 'b-9');
      expect(push.type, PushNotificationType.driverArrived);
      expect(push.title, 'Driver assigned');
      expect(push.body, 'Your driver is on the way');
      expect(push.channel, NotificationChannelKind.bookings);
    });

    test('decodes nested JSON sent as a string; top level wins', () {
      final push = PushNotificationModel.fromData(
        {
          'data': jsonEncode({'bookingId': 'b-1', 'type': 'nested'}),
          'type': 'driverArrived',
        },
        title: 'T',
        body: 'B',
        messageId: 'fcm-2',
      );
      expect(push.bookingId, 'b-1');
      expect(push.type, PushNotificationType.driverArrived);
      expect(push.id, 'fcm-2');
      expect((push.title, push.body), ('T', 'B'));
    });

    test('reads the real driverArrived push from the backend', () {
      final push = PushNotificationModel.fromData(const {
        'receiverId': 'r-1',
        'driverName': 'Test Driver',
        'body': 'Test Driver has reached the pickup location.',
        'type': 'driverArrived',
        'title': 'Your ride has arrived!',
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        'ticketId': 'TEST123',
        'bookingId': 'test-booking',
      }, messageId: 'fcm-3');
      expect(push.id, 'fcm-3');
      expect(push.type, PushNotificationType.driverArrived);
      expect(push.driverName, 'Test Driver');
      expect(push.ticketId, 'TEST123');
      expect(push.body, 'Test Driver has reached the pickup location.');
      expect(push.channel, NotificationChannelKind.bookings);
      expect(
        PushNotificationType.fromName('unknownType'),
        PushNotificationType.other,
      );
    });

    test('payload round-trips', () {
      const push = PushNotificationModel(
        id: 'n-2',
        title: 'Hi',
        body: 'There',
        bookingId: 'b-2',
        data: {'bookingId': 'b-2'},
      );
      final back = PushNotificationModel.fromPayload(push.toPayload())!;
      expect(back.id, 'n-2');
      expect(back.bookingId, 'b-2');
      expect((back.title, back.body), ('Hi', 'There'));
      expect(back.localId, push.localId);
    });

    test('bad payloads give null; no booking means the general channel', () {
      expect(PushNotificationModel.fromPayload(null), isNull);
      expect(PushNotificationModel.fromPayload('{a=1}'), isNull);
      expect(PushNotificationModel.fromPayload('[1]'), isNull);
      final push = PushNotificationModel.fromData(const {'title': 'x'});
      expect(push.channel, NotificationChannelKind.general);
      expect(push.dedupeId, 'x|null');
    });
  });

  group('notification routing', () {
    test('a booking push opens Trip history; others stay put', () {
      final trip = resolveNotificationRoute(
        const PushNotificationModel(id: '1', bookingId: 'b-1'),
      );
      expect(trip, isA<TripRoute>());
      expect(trip.location, TripHistoryScreen.routeName);
      expect(
        resolveNotificationRoute(const PushNotificationModel(id: '2')),
        isA<NoNavigation>(),
      );
    });

    test('waits on splash, drops when signed out, else ready', () {
      NotificationNavigationReadiness at(
        String? location, {
        bool signedIn = true,
      }) => notificationReadiness(
        currentLocation: location,
        splashLocation: '/splash',
        signedIn: signedIn,
      );
      expect(at(null), NotificationNavigationReadiness.wait);
      expect(at('/splash'), NotificationNavigationReadiness.wait);
      expect(
        at('/welcome', signedIn: false),
        NotificationNavigationReadiness.drop,
      );
      expect(at('/home'), NotificationNavigationReadiness.ready);
    });
  });
}
