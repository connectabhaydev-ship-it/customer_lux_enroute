import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/payment_method_entity.dart';
import 'payment_card_text.dart';

/// Saved cards to pay with; tapping a row selects it (radio on the end).
/// Skeleton rows while [loading]. Used by Ride Summary and Retry Tip.
class PaymentCardPicker extends StatelessWidget {
  const PaymentCardPicker({
    required this.cards,
    required this.selectedId,
    required this.onSelect,
    required this.tileKey,
    this.loading = false,
    super.key,
  });

  final List<PaymentMethodEntity> cards;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  /// Key of a row by its card id (per screen, Appium).
  final Key Function(String cardId) tileKey;
  final bool loading;

  /// Same-shaped rows shown as a skeleton.
  static final List<PaymentMethodEntity> _placeholders = List.unmodifiable([
    for (var i = 0; i < AppConstants.skeletonItemCount; i++)
      PaymentMethodEntity(id: '$i', maskedCard: AppStrings.maskedCardPrefix),
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = loading ? _placeholders : cards;
    final selectedId = loading ? null : this.selectedId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in rows) ...[
          Semantics(
            selected: card.id == selectedId,
            child: AppTile(
              key: tileKey(card.id),
              shape: AppTileShape.card,
              leadingSize: AppSizes.menuIconBox,
              leading: AppIconBox(
                child: UniversalImage(path: card.scheme.logoPath),
              ),
              title: card.title(l10n),
              subtitle: card.rowSubtitle(l10n),
              trailing: AppRadio(selected: card.id == selectedId),
              onTap: () => onSelect(card.id),
            ),
          ),
          if (card != rows.last) AppSpacing.vGapMd,
        ],
      ],
    ).skeletonize(loading: loading);
  }
}
