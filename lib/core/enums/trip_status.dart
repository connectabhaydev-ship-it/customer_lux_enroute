import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../localization/l10n/app_localizations.dart';

/// Where a trip stands. Pending / assigned trips are upcoming; completed /
/// cancelled ones are past. UI text and colour: [TripStatusX].
enum TripStatus {
  driverPending,
  driverAssigned,
  completed,
  cancelled;

  /// Not taken yet: shown under Upcoming and can still be cancelled.
  bool get isUpcoming => this == driverPending || this == driverAssigned;
}

/// UI text and colours for [TripStatus].
extension TripStatusX on TripStatus {
  /// "Driver pending", "Driver assigned", "Completed", "Cancelled".
  String label(AppLocalizations l10n) => switch (this) {
    TripStatus.driverPending => l10n.kDriverPending,
    TripStatus.driverAssigned => l10n.kDriverAssigned,
    TripStatus.completed => l10n.kTripCompleted,
    TripStatus.cancelled => l10n.kTripCancelled,
  };

  /// Yellow pending, gray assigned, green completed, red cancelled.
  AppTone get tone => switch (this) {
    TripStatus.driverPending => AppTone.warning,
    TripStatus.driverAssigned => AppTone.neutral,
    TripStatus.completed => AppTone.success,
    TripStatus.cancelled => AppTone.error,
  };

  /// Text / dot colour of the status.
  Color color(ColorScheme colors) => tone.color(colors);
}
