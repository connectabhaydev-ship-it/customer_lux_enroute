import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';

/// The booking choices as read-only lines, only those that apply: booking
/// code, booked on, hours, airport terminal / flight, meet & greet (and its sign name),
/// booster seat (Ride Summary, Trip Details). Keys are per screen (Appium).
class TripExtraDetails extends StatelessWidget {
  const TripExtraDetails({
    required this.trip,
    this.bookingIdKey,
    this.bookedOnKey,
    this.hoursKey,
    this.terminalKey,
    this.flightNumberKey,
    this.meetAndGreetKey,
    this.meetAndGreetNameKey,
    this.boosterSeatKey,
    super.key,
  });

  final TripEntity trip;
  final Key? bookingIdKey;
  final Key? bookedOnKey;
  final Key? hoursKey;
  final Key? terminalKey;
  final Key? flightNumberKey;
  final Key? meetAndGreetKey;
  final Key? meetAndGreetNameKey;
  final Key? boosterSeatKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hours = trip.bookedHours;
    final ticketId = trip.ticketId;
    final signName = trip.meetAndGreetName;
    final rows = [
      if (ticketId != null && ticketId.isNotEmpty)
        AppDetailRow(
          key: bookingIdKey,
          label: l10n.kBookingId,
          value: ticketId,
        ),
      if (trip.createdAt case final at?)
        AppDetailRow(
          key: bookedOnKey,
          label: l10n.kBookedOn,
          value: context.pickupDateTime(at),
        ),
      if (hours != null)
        AppDetailRow(
          key: hoursKey,
          label: l10n.kBookedHours,
          value: l10n.kHoursOption(hours),
        ),
      if (trip.airportPickup) ...[
        AppDetailRow(
          key: terminalKey,
          label: l10n.kTerminalNumber,
          value: trip.airportTerminal ?? '',
        ),
        AppDetailRow(
          key: flightNumberKey,
          label: l10n.kFlightNumber,
          value: trip.flightNumber ?? '',
        ),
        if (trip.meetAndGreet) ...[
          AppDetailRow(
            key: meetAndGreetKey,
            label: l10n.kMeetAndGreetService,
            value: l10n.kIncluded,
          ),
          if (signName != null && signName.isNotEmpty)
            AppDetailRow(
              key: meetAndGreetNameKey,
              label: l10n.kCustomerName,
              value: signName,
            ),
        ],
      ],
      if (trip.boosterSeat)
        AppDetailRow(
          key: boosterSeatKey,
          label: l10n.kKidsBoosterSeat,
          value: l10n.kIncluded,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows) ...[
          row,
          if (row != rows.last) AppSpacing.vGapSmd,
        ],
      ],
    );
  }
}
