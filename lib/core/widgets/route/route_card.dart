import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../common_divider.dart';
import 'route_stops.dart';

/// Bordered card with the PICKUP / DROP-OFF stops (pickup only when
/// [dropOff] is null or empty, e.g. hourly). White inside another card
/// ([onCard]), light gray on its own (trip details, Choose Ride).
/// [header] sits above the stops (trip details: pickup time and status);
/// [footer] sits under them after a divider (booking choices and note).
class RouteCard extends StatelessWidget {
  const RouteCard({
    required this.pickup,
    this.dropOff,
    this.onCard = false,
    this.addressMaxLines,
    this.header,
    this.footer,
    this.pickupTrailing,
    this.dropOffTrailing,
    super.key,
  });

  final String pickup;
  final String? dropOff;
  final bool onCard;

  /// See [RouteStops.addressMaxLines].
  final int? addressMaxLines;

  /// Extra content above the stops.
  final Widget? header;

  /// Extra content below the stops, after a divider.
  final Widget? footer;

  /// Optional widgets at the centre end of each stop (Ride Summary: edit).
  final Widget? pickupTrailing;
  final Widget? dropOffTrailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final dropOff = this.dropOff;
    final header = this.header;
    final footer = this.footer;
    final stops = RouteStops(
      accentCaptions: true,
      divided: true,
      addressMaxLines: addressMaxLines,
      stops: [
        RouteStop(
          caption: l10n.kPickupCaption,
          address: pickup,
          trailing: pickupTrailing,
        ),
        if (dropOff != null && dropOff.isNotEmpty)
          RouteStop(
            caption: l10n.kDropOffCaption,
            address: dropOff,
            trailing: dropOffTrailing,
          ),
      ],
    );
    return Container(
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: onCard ? colors.surface : colors.surfaceContainerHighest,
        borderRadius: onCard ? AppRadius.card : AppRadius.tripCard,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: header == null && footer == null
          ? stops
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null) ...[header, AppSpacing.vGapMd],
                stops,
                if (footer != null) ...[
                  AppSpacing.vGapSmd,
                  const CommonDivider(),
                  AppSpacing.vGapSmd,
                  footer,
                ],
              ],
            ),
    );
  }
}
