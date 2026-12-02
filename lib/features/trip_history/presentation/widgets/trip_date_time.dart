import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../domain/entities/trip_entity.dart';

/// "Tue, 13 Oct · 9:00 AM" for the trip's pickup time.
String tripDateTime(BuildContext context, TripEntity trip) =>
    context.pickupDateTime(trip.scheduledAt);
