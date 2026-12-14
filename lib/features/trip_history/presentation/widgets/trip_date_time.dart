import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../domain/entities/trip_entity.dart';

/// "Tue, 13 Oct · 9:00 AM" for the trip's pickup time.
String tripDateTime(BuildContext context, TripEntity trip) =>
    context.pickupDateTime(trip.scheduledAt);

/// [tripDateTime], plus the booked hours on an hourly ride:
/// "Tue, 13 Oct · 9:00 AM · 3 hours".
String tripDateTimeWithHours(BuildContext context, TripEntity trip) {
  final dateTime = tripDateTime(context, trip);
  final hours = trip.bookedHours;
  if (hours == null) return dateTime;
  final l10n = context.l10n;
  return l10n.kTripDateTimeHours(dateTime, l10n.kHoursOption(hours));
}
