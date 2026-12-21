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
import '../repositories/booking_repository.dart';

class BookingUseCase {
  BookingUseCase(this._repository);

  final BookingRepository _repository;

  Future<Either<Exception, BookingWindow>> getBookingWindow() =>
      _repository.getBookingWindow();

  Future<Either<Exception, HourlySettings>> getHourlySettings() =>
      _repository.getHourlySettings();

  Future<Either<Exception, List<VehicleOption>>> getVehicles(
    BookingDraft draft,
  ) => _repository.getVehicles(draft);

  Future<Either<Exception, FareEstimate>> estimateFare(
    BookingDraft draft,
    String vehicleId,
  ) => _repository.estimateFare(draft, vehicleId);

  Future<Either<Exception, ({BookingEntity booking, String message})>>
  createBooking(CreateBookingParams params) =>
      _repository.createBooking(params);

  Future<Either<Exception, ({List<BookingEntity> bookings, int totalCount})>>
  getBookings({
    required BookingTimeFilter time,
    required int offset,
    required int limit,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  }) => _repository.getBookings(
    time: time,
    offset: offset,
    limit: limit,
    sortBy: sortBy,
    sortOrder: sortOrder,
  );

  Future<Either<Exception, CancellationQuote>> getCancellationQuote(
    String bookingId,
  ) => _repository.getCancellationQuote(bookingId);

  Future<Either<Exception, ({BookingEntity booking, String message})>>
  cancelBooking(String bookingId) => _repository.cancelBooking(bookingId);

  Future<List<PlaceAddress>> getRecentDropOffs() =>
      _repository.getRecentDropOffs();

  Future<void> saveRecentDropOff(PlaceAddress place) =>
      _repository.saveRecentDropOff(place);

  Future<void> removeRecentDropOff(PlaceAddress place) =>
      _repository.removeRecentDropOff(place);

  Stream<List<PlaceAddress>> get recentDropOffChanges =>
      _repository.recentDropOffChanges;
}
