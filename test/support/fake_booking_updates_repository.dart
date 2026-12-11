import 'dart:async';

import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_entity.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_rating.dart';
import 'package:customer_lux_enroute/features/booking/domain/repositories/booking_updates_repository.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_updates_use_case.dart';
import 'package:dartz/dartz.dart';

/// Booking changes on demand: [push] sends one as if a push was fetched;
/// [refresh] answers from [bookings] (missing → [NotFoundException]) and
/// records the id in [refreshed].
class FakeBookingUpdatesRepository implements BookingUpdatesRepository {
  final StreamController<BookingEntity> _updates =
      StreamController<BookingEntity>.broadcast(sync: true);

  final Map<String, BookingEntity> bookings = {};
  final List<String> refreshed = [];

  @override
  Stream<BookingEntity> get updates => _updates.stream;

  void push(BookingEntity booking) => _updates.add(booking);

  @override
  void publish(BookingEntity booking) => push(booking);

  @override
  Future<Either<Exception, BookingEntity>> refresh(String bookingId) async {
    refreshed.add(bookingId);
    final booking = bookings[bookingId];
    if (booking == null) return const Left(NotFoundException());
    push(booking);
    return Right(booking);
  }

  final StreamController<BookingRating> _ratings =
      StreamController<BookingRating>.broadcast(sync: true);

  @override
  Stream<BookingRating> get ratings => _ratings.stream;

  @override
  void publishRating(BookingRating rating) => _ratings.add(rating);

  Future<void> close() async {
    await _updates.close();
    await _ratings.close();
  }
}

/// A [BookingUpdatesUseCase] over a fresh [FakeBookingUpdatesRepository].
BookingUpdatesUseCase fakeBookingUpdates([
  FakeBookingUpdatesRepository? repo,
]) => BookingUpdatesUseCase(repo ?? FakeBookingUpdatesRepository());
