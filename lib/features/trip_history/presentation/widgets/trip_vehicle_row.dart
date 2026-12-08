import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/trip_entity.dart';

/// Car image, vehicle type, "12 min - 4.6 km" and fare (design: top row of
/// the trip card and the vehicle box of trip details).
class TripVehicleRow extends StatelessWidget {
  const TripVehicleRow({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final muted = context.colors.onSurfaceVariant;
    final imageUrl = trip.vehicleImageUrl;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Narrow screens: the image shrinks (same ratio) and the fare scales
        // down, each to a share of the row, so the name keeps the most room.
        final sideMax = constraints.maxWidth * AppSizes.vehicleRowSideFactor;
        final thumbWidth = math.min(AppSizes.vehicleThumbWidth, sideMax);
        return Row(
          children: [
            AppIconBox(
              size: thumbWidth,
              height:
                  thumbWidth *
                  AppSizes.vehicleThumbHeight /
                  AppSizes.vehicleThumbWidth,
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
                  Text(
                    trip.vehicleType,
                    style: text.headlineSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Hidden while unknown (a booking before the API sends them).
                  if (trip.durationMinutes > 0 || trip.distanceKm > 0) ...[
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
                            context.l10n.kTripDurationDistance(
                              trip.durationMinutes,
                              NumberFormat('#,##0.#').format(trip.distanceKm),
                            ),
                            style: text.bodyMedium?.copyWith(color: muted),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            AppSpacing.hGapSm,
            // Natural width up to its share; shrinks to fit, never wraps or cuts.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: sideMax),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  CurrencyUtils.format(
                    trip.fare,
                    currencyCode: trip.currencyCode,
                  ),
                  style: text.headlineSmall,
                  maxLines: 1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
