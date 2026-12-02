import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/trip_entity.dart';

/// Trip History card: car, type, time and distance, fare, route, pickup
/// time, status and "View trip details ›".
class TripCard extends StatelessWidget {
  const TripCard({required this.trip, this.onViewDetails, super.key});

  final TripEntity trip;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = context.text;
    final muted = colors.onSurfaceVariant;
    final (statusText, tone) = switch (trip.status) {
      TripStatus.driverPending => (l10n.kDriverPending, AppTone.neutral),
      TripStatus.driverAssigned => (l10n.kDriverAssigned, AppTone.info),
      TripStatus.completed => (l10n.kTripCompleted, AppTone.success),
      TripStatus.cancelled => (l10n.kTripCancelled, AppTone.error),
    };
    final imageUrl = trip.vehicleImageUrl;
    return Container(
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: AppRadius.tripCard,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconBox(
                size: AppSizes.vehicleThumbWidth,
                height: AppSizes.vehicleThumbHeight,
                elevated: false,
                // TODO(icon): vehicle placeholder image when the trip has none.
                child: imageUrl == null
                    ? const SizedBox.shrink()
                    : UniversalImage.network(imageUrl, fit: BoxFit.contain),
              ),
              AppSpacing.hGapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.vehicleType, style: text.headlineSmall),
                    AppSpacing.vGapXxs,
                    Row(
                      children: [
                        UniversalImage(
                          path: Assets.svgs.clock.path,
                          width: AppSizes.iconXs,
                          height: AppSizes.iconXs,
                          color: muted,
                        ),
                        AppSpacing.hGapXs,
                        Flexible(
                          child: Text(
                            l10n.kTripDurationDistance(
                              trip.durationMinutes,
                              NumberFormat('#,##0.#').format(trip.distanceKm),
                            ),
                            style: text.bodyMedium?.copyWith(color: muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.hGapSm,
              Text(
                CurrencyUtils.format(
                  trip.fare,
                  currencyCode: trip.currencyCode,
                ),
                style: text.headlineSmall,
              ),
            ],
          ),
          AppSpacing.vGapSmd,
          Container(
            padding: AppSpacing.card,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.card,
              border: Border.all(
                color: colors.outlineVariant,
                width: AppSizes.borderThin,
              ),
            ),
            child: RouteStops(
              accentCaptions: true,
              divided: true,
              stops: [
                RouteStop(
                  caption: l10n.kPickupCaption,
                  address: trip.pickupAddress,
                ),
                RouteStop(
                  caption: l10n.kDropOffCaption,
                  address: trip.dropOffAddress,
                ),
              ],
            ),
          ),
          AppSpacing.vGapSmd,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.kTripDateTime(
                        DateTimeUtils.format(trip.scheduledAt, 'EEE, d MMM'),
                        DateTimeUtils.format(trip.scheduledAt, 'h:mm a'),
                      ),
                      style: text.labelMedium?.copyWith(color: colors.outline),
                    ),
                    AppSpacing.vGapXxs,
                    AppStatusLabel(text: statusText, tone: tone),
                  ],
                ),
              ),
              AppTextLink(
                key: TripHistoryWidgetKeys.viewDetailsLink(trip.id),
                text: l10n.kViewTripDetails,
                onTap: onViewDetails,
                style: text.labelMedium,
                // Design: 16 icon frame with a small chevron inside.
                trailing: SizedBox.square(
                  dimension: AppSizes.iconXs,
                  child: Center(
                    child: UniversalImage(
                      path: Assets.svgs.arrowRight.path,
                      height: AppSizes.chevronGlyph,
                      color: colors.tertiary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
