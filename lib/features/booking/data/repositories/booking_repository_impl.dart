import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/booking_window.dart';
import '../../domain/entities/cancellation_quote.dart';
import '../../domain/entities/create_booking_params.dart';
import '../../domain/entities/fare_estimate.dart';
import '../../domain/entities/hourly_settings.dart';
import '../../domain/entities/vehicle_option.dart';
import '../../domain/repositories/booking_repository.dart';
import '../data_sources/local/booking_local_data_source.dart';
import '../data_sources/remote/booking_remote_data_source.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._remote, this._local);

  final BookingRemoteDataSource _remote;
  final BookingLocalDataSource _local;

  @override
  Future<Either<Exception, BookingWindow>> getBookingWindow() =>
      guardCall(_remote.getBookingWindow);

  @override
  Future<Either<Exception, HourlySettings>> getHourlySettings() =>
      guardCall(_remote.getHourlySettings);

  @override
  Future<Either<Exception, List<VehicleOption>>> getVehicles(
    BookingDraft draft,
  ) => guardCall(() => _remote.getVehicles(draft));

  @override
  Future<Either<Exception, FareEstimate>> estimateFare(
    BookingDraft draft,
    String vehicleId,
  ) => guardCall(() => _remote.estimateFare(draft, vehicleId));

  @override
  Future<Either<Exception, ({BookingEntity booking, String message})>>
  createBooking(CreateBookingParams params) =>
      guardCall(() => _remote.createBooking(params));

  @override
  Future<Either<Exception, ({List<BookingEntity> bookings, int totalCount})>>
  getBookings({
    required BookingTimeFilter time,
    required int offset,
    required int limit,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  }) => guardCall(
    () => _remote.getBookings(
      time: time,
      offset: offset,
      limit: limit,
      sortBy: sortBy,
      sortOrder: sortOrder,
    ),
  );

  @override
  Future<Either<Exception, CancellationQuote>> getCancellationQuote(
    String bookingId,
  ) => guardCall(() => _remote.getCancellationQuote(bookingId));

  @override
  Future<Either<Exception, ({BookingEntity booking, String message})>>
  cancelBooking(String bookingId) =>
      guardCall(() => _remote.cancelBooking(bookingId));

  @override
  Future<List<PlaceAddress>> getRecentDropOffs() => _local.readRecentDropOffs();

  @override
  Future<void> saveRecentDropOff(PlaceAddress place) =>
      _local.saveRecentDropOff(place);

  @override
  Future<void> removeRecentDropOff(PlaceAddress place) =>
      _local.removeRecentDropOff(place);

  @override
  Stream<List<PlaceAddress>> get recentDropOffChanges =>
      _local.recentDropOffChanges;
}
