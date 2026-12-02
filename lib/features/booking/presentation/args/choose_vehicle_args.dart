import 'package:flutter/foundation.dart';

import '../../../../core/services/maps_service/place_address.dart';

/// Route `extra` for [ChooseVehicleScreen].
@immutable
class ChooseVehicleArgs {
  const ChooseVehicleArgs({
    required this.pickup,
    this.dropOff,
    this.scheduledAt,
  });

  final PlaceAddress pickup;

  /// Null for hourly rides.
  final PlaceAddress? dropOff;

  /// Pickup date and time from Where to?.
  final DateTime? scheduledAt;
}
