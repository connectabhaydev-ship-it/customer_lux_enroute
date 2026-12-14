import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_date_time.dart';
import 'trip_route_box.dart';
import 'trip_status_label.dart';
import 'trip_vehicle_row.dart';

/// Trip History card: car, type, time and distance, fare, route, pickup
/// time, status and "View trip details ›". The whole card and the link both
/// call [onViewDetails].
class TripCard extends StatelessWidget {
  const TripCard({required this.trip, this.onViewDetails, super.key});

  final TripEntity trip;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return PressableContainer(
      onTap: onViewDetails,
      child: AppSectionCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TripVehicleRow(trip: trip),
            AppSpacing.vGapSmd,
            TripRouteBox(trip: trip, onCard: true),
            AppSpacing.vGapSmd,
            Wrap(
              // Both sides size to their content; the link sits on the
              // trailing edge, level with the card's content. When both
              // don't fit (narrow screen, large text) the link moves under
              // the date instead of squeezing it.
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tripDateTime(context, trip),
                      style: text.labelMedium?.copyWith(color: colors.outline),
                    ),
                    AppSpacing.vGapXxs,
                    TripStatusLabel(
                      status: trip.status,
                      overdue: trip.showsOverdue,
                      overdueKey: TripHistoryWidgetKeys.overdueBadge(trip.id),
                    ),
                  ],
                ),
                AppTextLink(
                  key: TripHistoryWidgetKeys.viewDetailsLink(trip.id),
                  text: context.l10n.kViewTripDetails,
                  onTap: onViewDetails,
                  style: text.labelMedium,
                  // Chevron sits directly beside the text; the row centres
                  // it on the label's line (no padded icon frame).
                  trailing: UniversalImage(
                    path: Assets.svgs.arrowRight.path,
                    height: AppSizes.chevronGlyph,
                    color: colors.tertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
