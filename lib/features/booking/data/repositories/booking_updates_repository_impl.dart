import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../../../core/services/notification_service/notification_service.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/booking_rating.dart';
import '../../domain/repositories/booking_updates_repository.dart';
import '../data_sources/realtime/ride_tracking_realtime_data_source.dart';
import '../data_sources/remote/booking_remote_data_source.dart';

/// [BookingUpdatesRepository] fed by foreground pushes
/// ([BaseNotificationService.pushes]). It listens to pushes only while a
/// screen listens to [updates], so a push nobody shows costs no call.
/// MQTT first: a push about a booking already followed live
/// ([RideTrackingRealtimeDataSource.isLive]) is skipped, since its change
/// arrives on the booking topic. With MQTT down, the push fetches it.
class BookingUpdatesRepositoryImpl implements BookingUpdatesRepository {
  BookingUpdatesRepositoryImpl(this._remote, this._notifications, this._live) {
    _updates = StreamController<BookingEntity>.broadcast(
      onListen: _listenToPushes,
      onCancel: _stopListening,
    );
  }

  final BookingRemoteDataSource _remote;
  final BaseNotificationService _notifications;
  final RideTrackingRealtimeDataSource _live;
  late final StreamController<BookingEntity> _updates;
  final StreamController<BookingRating> _ratings =
      StreamController<BookingRating>.broadcast();
  StreamSubscription<PushNotificationModel>? _pushSub;

  /// The running fetch per booking id.
  final Map<String, Future<Either<Exception, BookingEntity>>> _running = {};

  /// Ids that changed again while their fetch ran: fetched once more after.
  final Set<String> _stale = {};

  static const String _tag = 'BookingUpdates';

  @override
  Stream<BookingEntity> get updates => _updates.stream;

  @override
  Future<Either<Exception, BookingEntity>> refresh(String bookingId) {
    final running = _running[bookingId];
    if (running != null) return running;
    final fetch = _fetch(bookingId);
    _running[bookingId] = fetch;
    return fetch;
  }

  @override
  void publish(BookingEntity booking) {
    if (!_updates.isClosed) _updates.add(booking);
  }

  @override
  Stream<BookingRating> get ratings => _ratings.stream;

  @override
  void publishRating(BookingRating rating) {
    if (!_ratings.isClosed) _ratings.add(rating);
  }

  Future<Either<Exception, BookingEntity>> _fetch(String bookingId) async {
    final result = await guardCall<BookingEntity>(
      () => _remote.getBooking(bookingId),
    );
    _running.removeWhere((id, _) => id == bookingId);
    result.fold(
      (error) => AppLogger.warning(
        'Booking $bookingId refresh failed',
        tag: _tag,
        error: error,
      ),
      publish,
    );
    if (_stale.remove(bookingId)) unawaited(refresh(bookingId));
    return result;
  }

  void _listenToPushes() => _pushSub ??= _notifications.pushes.listen(_onPush);

  void _stopListening() {
    unawaited(_pushSub?.cancel());
    _pushSub = null;
  }

  void _onPush(PushNotificationModel push) {
    final bookingId = push.bookingId;
    if (bookingId == null || !push.type.isBookingUpdate) return;
    if (!_updates.hasListener) return;
    if (_live.isLive(bookingId)) {
      AppLogger.debug('Push for $bookingId skipped: live on MQTT', tag: _tag);
      return;
    }
    // A fetch already running may predate this change: fetch once more after.
    if (_running.containsKey(bookingId)) {
      _stale.add(bookingId);
      return;
    }
    unawaited(refresh(bookingId));
  }

  /// Closes [updates] and [ratings] (GetIt calls it on reset).
  Future<void> dispose() async {
    _stopListening();
    await _updates.close();
    await _ratings.close();
  }
}
