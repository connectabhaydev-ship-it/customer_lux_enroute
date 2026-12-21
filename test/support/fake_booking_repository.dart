import 'dart:async';

import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_draft.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_entity.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_window.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/cancellation_quote.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/create_booking_params.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_estimate.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/hourly_settings.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/vehicle_option.dart';
import 'package:customer_lux_enroute/features/booking/domain/repositories/booking_repository.dart';
import 'package:dartz/dartz.dart';

import 'fake_vehicle_options.dart';

/// In-memory bookings: [FakeVehicleOptions], a [window] (none = the app's
/// own limits apply), and records of created / cancelled bookings. Set
/// [failure] to make every call fail with it.
/// 2, 3 or 4 hours, 20 miles included per hour.
const fakeHourlySettings = HourlySettings(
  minBookingHours: 2,
  maxBookingHours: 4,
  hourGap: 1,
  includedMilesPerHour: 20,
);

class FakeBookingRepository implements BookingRepository {
  FakeBookingRepository({
    this.window,
    this.hourlySettings = fakeHourlySettings,
    this.createdStatus = BookingStatus.scheduled,
    List<PlaceAddress> recentDropOffs = const [],
  }) : recentDropOffs = [...recentDropOffs];

  /// Saved drop-offs, newest first.
  final List<PlaceAddress> recentDropOffs;

  final BookingWindow? window;

  /// Returned by [getHourlySettings]; null fails the call.
  HourlySettings? hourlySettings;

  /// Calls to [getHourlySettings].
  int hourlySettingsLoads = 0;

  /// Status of a created booking (`cancelled` = the card hold failed).
  final BookingStatus createdStatus;
  final List<CreateBookingParams> created = [];
  final List<String> cancelled = [];

  /// What [getBookings] returns for each filter (none = empty list).
  final Map<BookingTimeFilter, List<BookingEntity>> bookings = {};

  /// The offsets [getBookings] was called with, in order.
  final List<int> bookingOffsets = [];

  /// The filters [getBookings] was called with, in order.
  final List<BookingTimeFilter> bookingCalls = [];

  /// The `sortBy` / `sortOrder` sent per `time`.
  final Map<BookingTimeFilter, (BookingSortBy?, SortOrder?)> bookingSorts = {};
  Exception? failure;

  /// Calls to [getBookingWindow].
  int windowLoads = 0;

  Future<Either<Exception, T>> _run<T>(T Function() value) async {
    final error = failure;
    return error == null ? Right(value()) : Left(error);
  }

  @override
  Future<Either<Exception, HourlySettings>> getHourlySettings() async {
    hourlySettingsLoads++;
    final s = hourlySettings;
    if (s == null) return Left(Exception('no settings'));
    return _run(() => s);
  }

  @override
  Future<Either<Exception, BookingWindow>> getBookingWindow() async {
    windowLoads++;
    final w = window;
    if (w == null) return Left(Exception('no window'));
    return _run(() => w);
  }

  @override
  Future<Either<Exception, List<VehicleOption>>> getVehicles(
    BookingDraft draft,
  ) => _run(() => FakeVehicleOptions.options);

  /// Fare of each fake vehicle (a vehicle missing here fails).
  static const Map<String, num> fares = {'fake-sedan': 70.99, 'fake-suv': 80};

  @override
  Future<Either<Exception, FareEstimate>> estimateFare(
    BookingDraft draft,
    String vehicleId,
  ) async {
    final fare = fares[vehicleId];
    if (fare == null) return Left(Exception('no fare'));
    return _run(() => FareEstimate(amount: fare));
  }

  @override
  Future<Either<Exception, ({BookingEntity booking, String message})>>
  createBooking(CreateBookingParams params) => _run(() {
    created.add(params);
    return (
      booking: BookingEntity(id: 'fake-booking', status: createdStatus),
      message: '',
    );
  });

  @override
  Future<Either<Exception, ({List<BookingEntity> bookings, int totalCount})>>
  getBookings({
    required BookingTimeFilter time,
    required int offset,
    required int limit,
    BookingSortBy? sortBy,
    SortOrder? sortOrder,
  }) => _run(() {
    bookingCalls.add(time);
    bookingOffsets.add(offset);
    bookingSorts[time] = (sortBy, sortOrder);
    final list = bookings[time] ?? const <BookingEntity>[];
    return (
      bookings: list.skip(offset).take(limit).toList(),
      totalCount: list.length,
    );
  });

  @override
  Future<Either<Exception, CancellationQuote>> getCancellationQuote(
    String bookingId,
  ) => _run(() => const CancellationQuote(message: 'Full refund'));

  @override
  Future<Either<Exception, ({BookingEntity booking, String message})>>
  cancelBooking(String bookingId) => _run(() {
    cancelled.add(bookingId);
    return (
      booking: BookingEntity(
        id: bookingId,
        status: BookingStatus.cancelled,
        scheduledAt: DateTime(2026, 12, 10, 9),
      ),
      message: '',
    );
  });

  @override
  Future<List<PlaceAddress>> getRecentDropOffs() async => [...recentDropOffs];

  @override
  Future<void> saveRecentDropOff(PlaceAddress place) async {
    recentDropOffs.insert(0, place);
    _changes.add([...recentDropOffs]);
  }

  final _changes = StreamController<List<PlaceAddress>>.broadcast();

  @override
  Stream<List<PlaceAddress>> get recentDropOffChanges => _changes.stream;

  @override
  Future<void> removeRecentDropOff(PlaceAddress place) async {
    recentDropOffs.remove(place);
    _changes.add([...recentDropOffs]);
  }
}
