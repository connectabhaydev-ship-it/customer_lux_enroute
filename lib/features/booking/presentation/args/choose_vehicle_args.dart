import 'package:flutter/foundation.dart';

import '../../domain/entities/booking_draft.dart';

/// Route `extra` for [ChooseVehicleScreen].
@immutable
class ChooseVehicleArgs {
  const ChooseVehicleArgs({required this.draft});

  /// The trip filled in on Where to?.
  final BookingDraft draft;
}
