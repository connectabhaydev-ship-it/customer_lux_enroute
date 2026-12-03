import 'package:dartz/dartz.dart';

import '../entities/booking_entity.dart';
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
}
