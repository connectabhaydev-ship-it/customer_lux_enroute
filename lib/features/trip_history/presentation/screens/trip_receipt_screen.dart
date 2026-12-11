import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import '../widgets/trip_date_time.dart';
import 'trip_details_screen.dart';

/// Receipt of a completed trip: date, pickup, drop-off, ride fare, the tip
/// once paid and total paid, with a support hint below.
class TripReceiptScreen extends StatelessWidget {
  const TripReceiptScreen({required this.trip, super.key});

  final TripEntity trip;

  static const String path = 'receipt';
  static const String routeName = '${TripDetailsScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = context.text;
    // TODO(trips): itemised fare (`trip.fareDetails`): not in the design.
    String money(num amount) =>
        CurrencyUtils.format(amount, currencyCode: trip.currencyCode);
    return AppScaffold(
      key: TripHistoryWidgetKeys.receiptPage,
      appBar: AppAppBar(title: l10n.kTripDetails),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionCard(
            color: colors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Field(
                  caption: l10n.kTripCaption,
                  value: tripDateTime(context, trip),
                  valueKey: TripHistoryWidgetKeys.receiptDateTimeText,
                ),
                AppSpacing.vGapSm,
                _Field(
                  caption: l10n.kPickupCaption,
                  value: trip.pickupAddress,
                  valueKey: TripHistoryWidgetKeys.receiptPickupText,
                ),
                AppSpacing.vGapSm,
                _Field(
                  caption: l10n.kDropOffCaption,
                  value: trip.dropOffAddress,
                  valueKey: TripHistoryWidgetKeys.receiptDropOffText,
                ),
                AppSpacing.vGapLg,
                _AmountRow(
                  label: l10n.kRideFare,
                  amount: money(trip.fareAmount),
                  amountKey: TripHistoryWidgetKeys.receiptRideFareText,
                  labelStyle: text.bodyLarge,
                  amountStyle: text.bodyLarge,
                ),
                if (trip.tipAmount case final tip? when trip.isTipPaid) ...[
                  AppSpacing.vGapSm,
                  _AmountRow(
                    label: l10n.kDriverTip,
                    amount: money(tip),
                    amountKey: TripHistoryWidgetKeys.receiptTipText,
                    labelStyle: text.bodyLarge,
                    amountStyle: text.bodyLarge,
                  ),
                ],
                AppSpacing.vGapSm,
                _AmountRow(
                  label: l10n.kTotalPaid,
                  amount: money(trip.amountPaid ?? trip.fare),
                  amountKey: TripHistoryWidgetKeys.receiptTotalPaidText,
                  labelStyle: text.titleMedium,
                  amountStyle: text.headlineSmall,
                ),
              ],
            ),
          ),
          AppSpacing.vGapMd,
          Text(
            l10n.kReceiptHelp,
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          AppSpacing.vGapLg,
        ],
      ),
    );
  }
}

/// Small gray caption over a value ("PICKUP" / "John F. Kennedy Airport").
class _Field extends StatelessWidget {
  const _Field({
    required this.caption,
    required this.value,
    required this.valueKey,
  });

  final String caption;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          caption,
          style: text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.vGapXxs,
        Text(value, key: valueKey, style: text.bodyLarge),
      ],
    );
  }
}

/// Label on the left, amount on the right.
class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    required this.amountKey,
    required this.labelStyle,
    required this.amountStyle,
  });

  final String label;
  final String amount;
  final Key amountKey;
  final TextStyle? labelStyle;
  final TextStyle? amountStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: labelStyle)),
        AppSpacing.hGapSm,
        Text(amount, key: amountKey, style: amountStyle),
      ],
    );
  }
}
