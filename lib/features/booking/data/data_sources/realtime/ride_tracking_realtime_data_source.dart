import '../../../../../core/enums/enums.dart';
import '../../../../../core/services/realtime_service/realtime_service.dart';
import '../../models/booking_live_event_model.dart';
import '../../models/driver_location_fix_model.dart';

/// A ride followed over MQTT: its booking topic (status, driver,
/// destination) and its driver's location topic. Exact topics only, never
/// wildcards (the broker login is shared).
abstract class RideTrackingRealtimeDataSource {
  /// Changes to [bookingId]; the retained state arrives first.
  Stream<BookingLiveEventModel> bookingEvents(String bookingId);

  /// Positions of [driverId]; the retained last fix arrives first.
  Stream<DriverLocationFixModel> driverLocation(String driverId);
}

class RideTrackingRealtimeDataSourceImpl
    implements RideTrackingRealtimeDataSource {
  RideTrackingRealtimeDataSourceImpl(this._realtime);

  final BaseRealtimeService _realtime;

  @override
  Stream<BookingLiveEventModel> bookingEvents(String bookingId) => _follow(
    _realtime.topics.booking(bookingId),
    RealtimeQos.atLeastOnce,
    BookingLiveEventModel.fromJson,
  );

  @override
  Stream<DriverLocationFixModel> driverLocation(String driverId) => _follow(
    _realtime.topics.driverLocation(driverId),
    RealtimeQos.atMostOnce,
    (json) => DriverLocationFixModel.fromJson(json, driverId: driverId),
  );

  /// Subscribed while listened to. Empty frames (a cleared retained topic)
  /// and frames that don't parse are skipped.
  Stream<T> _follow<T>(
    String topic,
    RealtimeQos qos,
    T? Function(Map<String, dynamic> json) parse,
  ) async* {
    final frames = _realtime.messages(topic);
    _realtime.subscribe(topic, qos: qos);
    try {
      await for (final message in frames) {
        final json = message.payload;
        final value = json == null ? null : parse(json);
        if (value != null) yield value;
      }
    } finally {
      _realtime.unsubscribe(topic);
    }
  }
}
