import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';

/// An airport trip's details in their own card (same card as the fare
/// breakdown): the meet & greet customer name, terminal and flight number.
/// Shown only when one applies ([hasAny]). Also used by Ride Summary.
class TripAirportCard extends StatelessWidget {
  const TripAirportCard({
    required this.trip,
    this.nameKey,
    this.terminalKey,
    this.flightNumberKey,
    super.key,
  });

  final TripEntity trip;

  /// Widget keys of the customer name, terminal and flight number rows
  /// (Appium).
  final Key? nameKey;
  final Key? terminalKey;
  final Key? flightNumberKey;

  /// Whether the trip has any airport detail to show.
  static bool hasAny(TripEntity trip) =>
      trip.airportPickup &&
      [
        _name(trip),
        trip.airportTerminal,
        trip.flightNumber,
      ].any((value) => value != null && value.isNotEmpty);

  /// The meet & greet sign name, only when the rider booked that service.
  static String? _name(TripEntity trip) =>
      trip.meetAndGreet ? trip.meetAndGreetName : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      (nameKey, l10n.kCustomerName, _name(trip)),
      (terminalKey, l10n.kTerminalNumber, trip.airportTerminal),
      (flightNumberKey, l10n.kFlightNumber, trip.flightNumber),
    ];
    final shown = [
      for (final (key, label, value) in rows)
        if (value != null && value.isNotEmpty)
          AppDetailRow(key: key, label: label, value: value),
    ];
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in shown.indexed) ...[
            if (i > 0) AppSpacing.vGapSmd,
            row,
          ],
        ],
      ),
    );
  }
}
