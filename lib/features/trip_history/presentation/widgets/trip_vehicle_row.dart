import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/trip_entity.dart';

/// Car image, vehicle type, "12 min - 4.6 km" and fare (design: top row of
/// the trip card and the vehicle box of trip details; same as the driver
/// app's `RideVehicleRow`). The fare is the breakdown's total when sent,
/// else the booked fare.
class TripVehicleRow extends StatelessWidget {
  const TripVehicleRow({
    required this.trip,
    this.farePosition = TripFarePosition.end,
    super.key,
  });

  final TripEntity trip;
  final TripFarePosition farePosition;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final muted = context.colors.onSurfaceVariant;
    final imageUrl = trip.vehicleImageUrl;
    final fare = CurrencyUtils.format(
      trip.fareDetails?.total ?? trip.fare,
      currencyCode: trip.currencyCode,
    );
    final titleStyle = text.headlineSmall;
    final fareBelow = farePosition == TripFarePosition.belowName;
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
              child: VehicleImage(imageUrl),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WordFitText(
                    trip.vehicleType,
                    style: titleStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (fareBelow) ...[
                    AppSpacing.vGapXxs,
                    // Scales down on narrow screens, never wraps or cuts.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(fare, style: titleStyle, maxLines: 1),
                    ),
                  ],
                  // Hidden while unknown (a booking before the API sends them).
                  if (trip.durationMinutes > 0 || trip.distanceMiles > 0) ...[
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
                              NumberFormat(AppConstants.distancePattern).format(
                                AppConstants.distanceUnit.fromMiles(
                                  trip.distanceMiles,
                                ),
                              ),
                              AppConstants.distanceUnit.label(context.l10n),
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
            if (!fareBelow) ...[
              AppSpacing.hGapSm,
              // Natural width up to its share; shrinks to fit, never wraps or cuts.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: sideMax),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(fare, style: titleStyle, maxLines: 1),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
