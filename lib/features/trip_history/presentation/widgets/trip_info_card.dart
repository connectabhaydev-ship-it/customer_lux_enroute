import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';

/// The trip card on Trip Details (same layout as the driver app's Ride
/// Details trip card): [header] (pickup time, status, ride times …) above
/// the PICKUP / DROP-OFF stops, then the booster seat and meet & greet as
/// read-only ticks, and the rider's note. Booked hours show in the header's
/// date line; airport details have their own card. Also used by Ride Summary.
class TripInfoCard extends StatelessWidget {
  const TripInfoCard({
    required this.trip,
    required this.header,
    this.routeKey,
    this.boosterSeatKey,
    this.meetAndGreetKey,
    this.noteKey,
    super.key,
  });

  final TripEntity trip;
  final Widget header;

  /// Widget keys of the route card, booster seat and meet & greet ticks and
  /// the note (Appium).
  final Key? routeKey;
  final Key? boosterSeatKey;
  final Key? meetAndGreetKey;
  final Key? noteKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = trip.note;
    final rest = [
      if (trip.boosterSeat)
        AppCheckbox(
          key: boosterSeatKey,
          value: true,
          // Read-only: the rider chose it.
          onChanged: (_) {},
          label: l10n.kIncludingKidsBoosterSeat,
        ),
      if (trip.airportPickup && trip.meetAndGreet)
        AppCheckbox(
          key: meetAndGreetKey,
          value: true,
          // Read-only: the rider chose it.
          onChanged: (_) {},
          label: l10n.kMeetAndGreetService,
        ),
      if (note != null && note.isNotEmpty)
        _LabeledText(key: noteKey, label: l10n.kNoteLabel, value: note),
    ];
    return RouteCard(
      key: routeKey,
      pickup: trip.pickupAddress,
      dropOff: trip.dropOffAddress,
      header: header,
      footer: rest.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, item) in rest.indexed) ...[
                  if (i > 0) AppSpacing.vGapSm,
                  item,
                ],
              ],
            ),
    );
  }
}

/// A bold label over its value in muted small text (the rider's note).
class _LabeledText extends StatelessWidget {
  const _LabeledText({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: text.labelLarge),
        AppSpacing.vGapXs,
        Text(
          value,
          style: text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
