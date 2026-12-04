import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_section.dart';

/// Trip Details' "Cancellation Charges" section (cancelled trips), kept
/// apart from the ride's Fare Breakdown: the fee charged with its share of
/// the fare, or "No cancellation charge".
class TripCancellationCharges extends StatelessWidget {
  const TripCancellationCharges({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final fee = trip.cancellationFee(l10n);
    final percent = fee?.percentage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSpacing.vGapLg,
        Text(l10n.kCancellationChargesTitle, style: text.titleMedium),
        AppSpacing.vGapMd,
        TripSection(
          child: fee == null
              ? Text(
                  l10n.kNoCancellationCharge,
                  key: TripHistoryWidgetKeys.detailsNoCancellationChargeText,
                  style: text.bodyMedium,
                )
              : AppDetailRow(
                  key: TripHistoryWidgetKeys.detailsCancellationChargesRow,
                  label: fee.label,
                  note:
                      fee.note ??
                      (percent != null && percent > 0
                          ? l10n.kPercentOfFare(percent)
                          : null),
                  value: CurrencyUtils.format(
                    fee.amount,
                    currencyCode: trip.currencyCode,
                  ),
                ),
        ),
      ],
    );
  }
}
