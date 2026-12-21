import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_driver_header.dart';
import 'trip_vehicle_row.dart';

/// One card with the driver (when assigned, with chat and call while the
/// ride is live), the vehicle in a white inner
/// card (fare at the end of the row, or under the name), then the booking ID with the booked-on date below it (Trip Details; same
/// layout as the driver app's Ride Details overview card). Ride Summary
/// shows it with the vehicle only.
class TripOverviewCard extends StatelessWidget {
  const TripOverviewCard({
    required this.trip,
    this.driverKey,
    this.vehicleKey,
    this.bookingIdKey,
    this.bookedOnKey,
    this.farePosition = TripFarePosition.end,
    super.key,
  });

  final TripEntity trip;

  /// Widget keys of the driver header, vehicle row, booking ID and booked-on
  /// date (Appium).
  final Key? driverKey;
  final Key? vehicleKey;
  final Key? bookingIdKey;
  final Key? bookedOnKey;

  /// Where the vehicle row shows the fare.
  final TripFarePosition farePosition;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ticketId = trip.ticketId;
    final hasTicket = ticketId != null && ticketId.isNotEmpty;
    final bookedAt = trip.createdAt;
    if (trip.driver == null && !hasTicket && bookedAt == null) {
      return AppSectionCard(
        child: TripVehicleRow(
          key: vehicleKey,
          trip: trip,
          farePosition: farePosition,
        ),
      );
    }
    final parts = <Widget>[
      if (trip.driver case final driver?)
        TripDriverHeader(
          key: driverKey,
          driver: driver,
          status: trip.status,
          // Chat and call while the ride is live (as on Active Ride).
          showActions: true,
          chatKey: TripHistoryWidgetKeys.detailsChatButton,
          callKey: TripHistoryWidgetKeys.detailsCallButton,
          chatBadgeKey: TripHistoryWidgetKeys.detailsChatUnreadBadge,
        ),
      AppSectionCard(
        color: context.colors.surface,
        child: TripVehicleRow(
          key: vehicleKey,
          trip: trip,
          farePosition: farePosition,
        ),
      ),
      if (hasTicket || bookedAt != null)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasTicket)
              _LabelValue(
                key: bookingIdKey,
                label: l10n.kBookingIdLabel,
                value: ticketId,
              ),
            if (hasTicket && bookedAt != null) AppSpacing.vGapXs,
            if (bookedAt != null)
              _LabelValue(
                key: bookedOnKey,
                label: l10n.kBookedOnLabel,
                value: context.pickupDateTime(bookedAt),
              ),
          ],
        ),
    ];
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) AppSpacing.vGapMd,
            part,
          ],
        ],
      ),
    );
  }
}

/// "Label: **value**" line (booking ID, booked on).
class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Text.rich(
      TextSpan(
        text: label,
        style: text.bodyMedium,
        children: [
          TextSpan(
            text: value,
            style: text.titleSmall?.copyWith(fontWeight: AppFonts.semiBold),
          ),
        ],
      ),
    );
  }
}
