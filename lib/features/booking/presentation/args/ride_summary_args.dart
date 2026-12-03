import 'package:flutter/foundation.dart';

import '../../domain/entities/booking_draft.dart';
import '../../domain/entities/vehicle_option.dart';

/// Route `extra` for [RideSummaryScreen].
@immutable
class RideSummaryArgs {
  const RideSummaryArgs({required this.draft, required this.vehicle});

  /// The trip from Where to?.
  final BookingDraft draft;

  /// The vehicle chosen on Choose your Ride, with its estimated fare.
  final VehicleOption vehicle;
}
