import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/trip_entity.dart';

/// Car image, vehicle type, "12 min - 4.6 Km" and fare (design: top row of
/// the trip card and the vehicle box of trip details).
class TripVehicleRow extends StatelessWidget {
  const TripVehicleRow({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final muted = context.colors.onSurfaceVariant;
    final imageUrl = trip.vehicleImageUrl;
    return Row(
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
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        AppSpacing.hGapSm,
        Text(
          CurrencyUtils.format(trip.fare, currencyCode: trip.currencyCode),
          style: text.headlineSmall,
        ),
      ],
    );
  }
}
