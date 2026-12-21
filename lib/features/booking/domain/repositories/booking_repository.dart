import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../entities/booking_draft.dart';
import '../entities/booking_entity.dart';
import '../entities/booking_window.dart';
import '../entities/cancellation_quote.dart';
import '../entities/create_booking_params.dart';
import '../entities/fare_estimate.dart';
import '../entities/hourly_settings.dart';
import '../entities/vehicle_option.dart';

/// The rider's bookings. Messages are the server's readable text, `''` when
/// it sent only "Success".
abstract class BookingRepository {
  Future<Either<Exception, BookingWindow>> getBookingWindow();

  /// Admin's hourly booking settings (hours offered, miles per hour).
  Future<Either<Exception, HourlySettings>> getHourlySettings();

  /// The vehicle catalogue for the trip (all ride types; filter with
  /// [VehicleOption.offers]).
  Future<Either<Exception, List<VehicleOption>>> getVehicles(
    BookingDraft draft,
  );

  /// Estimated fare of the trip on [vehicleId], with its breakdown.
  Future<Either<Exception, FareEstimate>> estimateFare(
    BookingDraft draft,
    String vehicleId,
  );

  /// The new booking. Its status is `cancelled` when the fare couldn't be
  /// held on the card.
  Future<Either<Exception, ({BookingEntity booking, String message})>>
  createBooking(CreateBookingParams params);

  /// One page of the rider's bookings for [time], with the total count.
  Future<Either<Exception, ({List<BookingEntity> bookings, int totalCount})>>
  getBookings({
    required BookingTimeFilter time,
    required int offset,
    required int limit,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  });

  Future<Either<Exception, CancellationQuote>> getCancellationQuote(
    String bookingId,
  );

  /// The cancelled booking, with its refund and charges.
  Future<Either<Exception, ({BookingEntity booking, String message})>>
  cancelBooking(String bookingId);

  /// Drop-offs of the rider's booked rides, newest first (stored locally).
  Future<List<PlaceAddress>> getRecentDropOffs();

  /// Remembers [place] as the latest booked drop-off.
  Future<void> saveRecentDropOff(PlaceAddress place);

  /// Forgets a recent drop-off.
  Future<void> removeRecentDropOff(PlaceAddress place);

  /// The recent drop-offs after every save or remove.
  Stream<List<PlaceAddress>> get recentDropOffChanges;
}
