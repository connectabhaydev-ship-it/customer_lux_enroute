import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../../trip_history/domain/entities/trip_entity.dart';
import '../../domain/entities/vehicle_option.dart';

/// Route `extra` for [BookingConfirmationScreen].
@immutable
class BookingConfirmationArgs {
  const BookingConfirmationArgs({
    required this.vehicle,
    required this.pickup,
    this.dropOff,
    this.scheduledAt,
    this.distanceKm,
  });

  final VehicleOption vehicle;
  final PlaceAddress pickup;

  /// Null for hourly rides.
  final PlaceAddress? dropOff;

  /// Pickup date and time chosen on Where to?.
  final DateTime? scheduledAt;

  /// Route distance from Choose your Ride.
  final double? distanceKm;

  /// The booking as a trip, for the shared Cancel Ride page.
  // TODO(booking): use the trip from the booking API (id, duration).
  TripEntity toTrip() => TripEntity(
    id: '',
    vehicleType: vehicle.name,
    vehicleImageUrl: vehicle.imageUrl,
    durationMinutes: 0,
    distanceKm: distanceKm ?? 0,
    fare: vehicle.fare,
    currencyCode: vehicle.currencyCode,
    pickupAddress: pickup.label,
    dropOffAddress: dropOff?.label ?? '',
    scheduledAt: scheduledAt ?? DateTime.now(),
    status: TripStatus.driverPending,
  );
}
