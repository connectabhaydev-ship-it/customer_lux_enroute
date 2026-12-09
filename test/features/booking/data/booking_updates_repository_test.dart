import 'dart:async';

import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/notification_service/notification_service.dart';
import 'package:customer_lux_enroute/features/booking/data/data_sources/realtime/ride_tracking_realtime_data_source.dart';
import 'package:customer_lux_enroute/features/booking/data/data_sources/remote/booking_remote_data_source.dart';
import 'package:customer_lux_enroute/features/booking/data/models/booking_model.dart';
import 'package:customer_lux_enroute/features/booking/data/repositories/booking_updates_repository_impl.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_notification_service.dart';

/// Counts `getBooking` calls; each answers when [answer] completes.
class _Remote extends Fake implements BookingRemoteDataSource {
  final List<String> calls = [];
  Completer<void> answer = Completer<void>()..complete();

  @override
  Future<BookingModel> getBooking(String bookingId) async {
    calls.add(bookingId);
    await answer.future;
    return BookingModel.fromJson({'_id': bookingId, 'status': 'enRoute'});
  }
}

/// Bookings in [live] count as followed on a connected broker.
class _Live extends Fake implements RideTrackingRealtimeDataSource {
  final Set<String> live = {};

  @override
  bool isLive(String bookingId) => live.contains(bookingId);
}

PushNotificationModel _push(PushNotificationType type, [String id = 'b-1']) =>
    PushNotificationModel(id: '${type.name}$id', type: type, bookingId: id);

void main() {
  late _Remote remote;
  late FakeNotificationService notifications;
  late _Live live;
  late BookingUpdatesRepositoryImpl repo;

  setUp(() {
    remote = _Remote();
    notifications = FakeNotificationService();
    live = _Live();
    repo = BookingUpdatesRepositoryImpl(remote, notifications, live);
  });

  tearDown(() => repo.dispose());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  test('no screen listening: a push costs no call', () async {
    notifications.pushController.add(_push(PushNotificationType.rideStarted));
    await flush();
    expect(remote.calls, isEmpty);
  });

  test('MQTT live for the booking: the push costs no call', () async {
    final sub = repo.updates.listen((_) {});
    live.live.add('b-1');
    notifications.pushController
      ..add(_push(PushNotificationType.driverArrived))
      ..add(_push(PushNotificationType.rideStarted, 'b-2'));
    await flush();
    await flush();
    expect(remote.calls, ['b-2']);
    await sub.cancel();
  });

  test('a booking push fetches that booking once and sends it', () async {
    final got = <BookingEntity>[];
    final sub = repo.updates.listen(got.add);
    notifications.pushController
      ..add(_push(PushNotificationType.driverAccepted))
      ..add(_push(PushNotificationType.newMessage))
      ..add(_push(PushNotificationType.referralUsed));
    await flush();
    await flush();
    expect(remote.calls, ['b-1']);
    expect(got.single.id, 'b-1');
    await sub.cancel();
  });

  test(
    'pushes during a fetch add one follow-up; refresh calls share',
    () async {
      final sub = repo.updates.listen((_) {});
      remote.answer = Completer<void>();
      notifications.pushController.add(
        _push(PushNotificationType.driverDeparted),
      );
      await flush();
      notifications.pushController
        ..add(_push(PushNotificationType.driverArrived))
        ..add(_push(PushNotificationType.waitingStart));
      unawaited(repo.refresh('b-1'));
      await flush();
      expect(remote.calls, ['b-1']);
      remote.answer.complete();
      await flush();
      await flush();
      expect(remote.calls, ['b-1', 'b-1']);
      await sub.cancel();
    },
  );
}
