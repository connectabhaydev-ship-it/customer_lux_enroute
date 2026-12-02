import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';

/// Bordered box with the trip's PICKUP / DROP-OFF stops. White inside a
/// trip card ([onCard]), light gray on its own (trip details).
class TripRouteBox extends StatelessWidget {
  const TripRouteBox({required this.trip, this.onCard = false, super.key});

  final TripEntity trip;
  final bool onCard;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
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
      child: RouteStops(
        accentCaptions: true,
        divided: true,
        stops: [
          RouteStop(caption: l10n.kPickupCaption, address: trip.pickupAddress),
          RouteStop(
            caption: l10n.kDropOffCaption,
            address: trip.dropOffAddress,
          ),
        ],
      ),
    );
  }
}
