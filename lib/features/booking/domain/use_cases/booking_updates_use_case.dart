import 'package:dartz/dartz.dart';

import '../entities/booking_entity.dart';
import '../entities/booking_rating.dart';
import '../repositories/booking_updates_repository.dart';

/// Live booking changes for the screens that show a booking.
class BookingUpdatesUseCase {
  BookingUpdatesUseCase(this._repository);

  final BookingUpdatesRepository _repository;

  /// Every booking fetched after a change (push or [refresh]).
  Stream<BookingEntity> get updates => _repository.updates;

  /// Fetches one booking by id; the result also goes out on [updates].
  Future<Either<Exception, BookingEntity>> refresh(String bookingId) =>
      _repository.refresh(bookingId);

  /// [refresh] after [wait]: something is still running on the server.
  Future<Either<Exception, BookingEntity>> refreshAfter(
    Duration wait,
    String bookingId,
  ) => Future.delayed(wait, () => refresh(bookingId));

  /// Sends a booking already fresh from another call (e.g. cancel) on
  /// [updates], so every screen showing it moves it without a reload.
  void publish(BookingEntity booking) => _repository.publish(booking);

  /// Ratings and tip results, applied to the trip without a fetch.
  Stream<BookingRating> get ratings => _repository.ratings;

  void publishRating(BookingRating rating) => _repository.publishRating(rating);
}
