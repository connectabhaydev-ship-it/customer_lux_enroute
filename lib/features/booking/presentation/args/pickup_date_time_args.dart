import 'package:flutter/foundation.dart';

/// Route `extra` for [PickupDateTimeScreen].
@immutable
class PickupDateTimeArgs {
  const PickupDateTimeArgs({this.initial});

  /// Pickup date and time already chosen on Where to?, if any.
  final DateTime? initial;
}
