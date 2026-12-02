import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../domain/entities/trip_entity.dart';

/// "Tue, 13 Oct · 9:00 AM" for the trip's pickup time.
String tripDateTime(BuildContext context, TripEntity trip) =>
    context.l10n.kTripDateTime(
      DateTimeUtils.format(trip.scheduledAt, 'EEE, d MMM'),
      DateTimeUtils.format(trip.scheduledAt, 'h:mm a'),
    );
