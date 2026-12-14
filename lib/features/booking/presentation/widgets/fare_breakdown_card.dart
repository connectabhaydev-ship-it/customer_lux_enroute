import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/fare_breakdown_mixin.dart';
import '../../domain/entities/fare_details.dart';

/// A fare's lines: charges (with notes), then any discounts under a
/// subtotal, then the total under a divider, bold and large (Ride Summary,
/// Trip Details). Keys are per screen (Appium).
class FareBreakdownCard extends StatelessWidget {
  const FareBreakdownCard({
    required this.fare,
    required this.currencyCode,
    required this.rowKey,
    this.subtotalKey,
    this.totalKey,
    this.totalLabel,
    super.key,
  });

  final FareBreakdownMixin fare;
  final String currencyCode;

  /// Key of a line by its fare type.
  final Key Function(String fareType) rowKey;
  final Key? subtotalKey;
  final Key? totalKey;

  /// The total's label; "Total" when null.
  final String? totalLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    String money(num amount) =>
        CurrencyUtils.format(amount, currencyCode: currencyCode);
    final discounts = fare.fareDiscounts;
    Widget row(FareCharge line, {bool discount = false}) => AppDetailRow(
      key: rowKey(line.key),
      label: line.label,
      note: line.note,
      value: money(discount ? -line.amount.abs() : line.amount),
    );
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in fare.fareCharges(l10n)) ...[
            row(line),
            AppSpacing.vGapSmd,
          ],
          if (discounts.isNotEmpty) ...[
            AppDetailRow(
              key: subtotalKey,
              label: l10n.kSubtotal,
              value: money(fare.fareSubtotal),
            ),
            AppSpacing.vGapSmd,
            for (final line in discounts) ...[
              row(line, discount: true),
              AppSpacing.vGapSmd,
            ],
          ],
          AppSpacing.vGapXs,
          const CommonDivider(),
          AppSpacing.vGapMd,
          Row(
            key: totalKey,
            children: [
              Expanded(
                child: Text(totalLabel ?? l10n.kTotal, style: text.titleMedium),
              ),
              AppSpacing.hGapMd,
              Text(money(fare.fareTotal), style: text.headlineSmall),
            ],
          ),
        ],
      ),
    );
  }
}
