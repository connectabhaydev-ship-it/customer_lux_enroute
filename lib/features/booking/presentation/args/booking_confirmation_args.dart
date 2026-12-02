import 'package:flutter/foundation.dart';

import '../../../../core/services/maps_service/place_address.dart';
import '../../domain/entities/vehicle_option.dart';

/// Route `extra` for [BookingConfirmationScreen].
@immutable
class BookingConfirmationArgs {
  const BookingConfirmationArgs({
    required this.vehicle,
    required this.pickup,
    this.dropOff,
    this.scheduledAt,
  });

  final VehicleOption vehicle;
  final PlaceAddress pickup;

  /// Null for hourly rides.
  final PlaceAddress? dropOff;

  /// Pickup date and time chosen on Where to?.
  final DateTime? scheduledAt;
}
