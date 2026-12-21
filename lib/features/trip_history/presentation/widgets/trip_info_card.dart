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
    this.pickupTrailing,
    this.dropOffTrailing,
    this.onBoosterSeatChanged,
    this.onMeetAndGreetChanged,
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

  /// See [RouteCard.pickupTrailing] (Ride Summary: edit icons).
  final Widget? pickupTrailing;
  final Widget? dropOffTrailing;

  /// Given (Ride Summary): the tick is shown on or off and can be changed;
  /// otherwise it shows only when chosen, read-only. Meet & greet needs an
  /// airport pickup either way.
  final ValueChanged<bool>? onBoosterSeatChanged;
  final ValueChanged<bool>? onMeetAndGreetChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = trip.note;
    final rest = [
      if (trip.boosterSeat || onBoosterSeatChanged != null)
        AppCheckbox(
          key: boosterSeatKey,
          value: trip.boosterSeat,
          // Read-only unless editable: the rider chose it.
          onChanged: onBoosterSeatChanged ?? (_) {},
          label: l10n.kIncludingKidsBoosterSeat,
        ),
      if (trip.airportPickup &&
          (trip.meetAndGreet || onMeetAndGreetChanged != null))
        AppCheckbox(
          key: meetAndGreetKey,
          value: trip.meetAndGreet,
          onChanged: onMeetAndGreetChanged ?? (_) {},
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
      pickupTrailing: pickupTrailing,
      dropOffTrailing: dropOffTrailing,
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
