import 'package:flutter/foundation.dart';

import '../../../trip_history/domain/entities/trip_entity.dart';
import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/vehicle_option.dart';
import 'booking_trip.dart';

/// Route `extra` for [BookingConfirmationScreen].
@immutable
class BookingConfirmationArgs {
  const BookingConfirmationArgs({
    required this.bookingId,
    required this.vehicle,
    required this.draft,
  });

  /// The created booking (`bookingId`), used to cancel it.
  final String bookingId;
  final VehicleOption vehicle;

  /// The booked trip.
  final BookingDraft draft;

  /// The booking as a trip, for the shared Cancel Ride page.
  TripEntity toTrip() =>
      bookingTrip(draft: draft, vehicle: vehicle, id: bookingId);
}
