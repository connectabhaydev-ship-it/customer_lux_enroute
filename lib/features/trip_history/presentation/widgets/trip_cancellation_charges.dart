import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_section.dart';

/// Trip Details' "Cancellation Charges" section (cancelled trips), kept
/// apart from the ride's Fare Breakdown: `cancellationBreakdown.amount`
/// (not the fare total) with the server's label, or "No cancellation
/// charge" when it is 0 or missing.
class TripCancellationCharges extends StatelessWidget {
  const TripCancellationCharges({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final bill = trip.cancellationBreakdown;
    final charged = bill != null && bill.isCharged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSpacing.vGapLg,
        Text(l10n.kCancellationChargesTitle, style: text.titleMedium),
        AppSpacing.vGapMd,
        TripSection(
          child: charged
              ? AppDetailRow(
                  key: TripHistoryWidgetKeys.detailsCancellationChargesRow,
                  // The server's label carries the share and fare
                  // ("Cancellation charge (50% of \$400)").
                  label:
                      bill.label ??
                      FareComponentType.cancellationCharges.label(l10n),
                  value: CurrencyUtils.format(
                    bill.amount,
                    currencyCode: trip.currencyCode,
                  ),
                )
              : Text(
                  l10n.kNoCancellationCharge,
                  key: TripHistoryWidgetKeys.detailsNoCancellationChargeText,
                  style: text.bodyMedium,
                ),
        ),
      ],
    );
  }
}
