import 'package:dartz/dartz.dart';

import '../entities/booking_entity.dart';
import '../entities/booking_rating.dart';

/// Live booking changes. A booking is fetched by id (one call) when a push
/// says it changed, or when a screen asks; every fetched booking goes out on
/// [updates] so all screens showing it update without reloading a list.
abstract class BookingUpdatesRepository {
  /// Bookings fetched after a change. Pushes are only acted on while
  /// something listens: no listener, no call.
  Stream<BookingEntity> get updates;

  /// Fetches one booking and sends it on [updates]. Calls for the same id
  /// while one is running share it; a push that arrives meanwhile adds one
  /// follow-up fetch, since the running one may predate it.
  Future<Either<Exception, BookingEntity>> refresh(String bookingId);

  /// Sends a booking the app already has fresh (e.g. the response of a
  /// cancel) on [updates], without a fetch.
  void publish(BookingEntity booking);

  /// Ratings and tip results sent with [publishRating].
  Stream<BookingRating> get ratings;

  /// Sends a rating or tip result on [ratings], so screens showing the trip
  /// apply it without a fetch.
  void publishRating(BookingRating rating);
}
