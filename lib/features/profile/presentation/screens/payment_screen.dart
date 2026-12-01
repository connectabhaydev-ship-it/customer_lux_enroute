import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../bloc/payment_methods_cubit.dart';
import 'card_details_screen.dart';

/// Payment: saved cards (logo, bank, masked number, delete) and "+" to add one.
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  static const String routeName = '/profile/$path';

  /// Path segment, relative to the parent route.
  static const String path = 'payment';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<PaymentMethodsCubit>(),
    child: const _PaymentView(),
  );
}

class _PaymentView extends StatelessWidget {
  const _PaymentView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: ProfileWidgetKeys.paymentPage,
      appBar: AppAppBar(
        title: l10n.kPayment,
        actions: [
          AppCircleButton(
            key: ProfileWidgetKeys.paymentAddButton,
            icon: UniversalImage(path: Assets.svgs.add.path),
            semanticLabel: l10n.kAddCard,
            onTap: () => context.push(CardDetailsScreen.addRouteName),
          ),
        ],
      ),
      body: BlocBuilder<PaymentMethodsCubit, List<PaymentMethodEntity>>(
        builder: (context, cards) => AppAnimatedSwitcher(
          child: cards.isEmpty
              ? AppEmptyState(
                  key: ProfileWidgetKeys.paymentEmptyState,
                  title: l10n.kNoSavedCards,
                  message: l10n.kNoSavedCardsMessage,
                )
              : ListView.separated(
                  padding: AppSpacing.vLg,
                  itemCount: cards.length,
                  separatorBuilder: (_, _) => AppSpacing.vGapMd,
                  itemBuilder: (context, i) => EntranceAnimation(
                    delay: AppMotion.stagger(i),
                    child: _CardTile(card: cards[i]),
                  ),
                ),
        ),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card});

  final PaymentMethodEntity card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final logo = card.logoUrl;
    return AppTile(
      key: ProfileWidgetKeys.paymentCardTile(card.id),
      shape: AppTileShape.card,
      leadingSize: AppSizes.menuIconBox,
      onTap: () => context.push(CardDetailsScreen.routeName, extra: card),
      leading: AppIconBox(
        child: logo == null
            ? const SizedBox.shrink() // TODO(icon): card placeholder logo
            : UniversalImage(path: logo, fit: BoxFit.contain),
      ),
      title: card.bankName,
      subtitle: '${AppStrings.maskedCardPrefix}${card.last4}',
      trailing: PressableContainer(
        key: ProfileWidgetKeys.paymentCardDeleteButton(card.id),
        semanticLabel: context.l10n.kRemoveCard,
        onTap: () => _confirmRemove(context),
        child: Padding(
          padding: AppSpacing.allXs,
          child: UniversalImage(
            path: Assets.svgs.bin.path,
            color: colors.error,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<PaymentMethodsCubit>();
    final confirmed = await AppDialog.show(
      context,
      icon: UniversalImage(path: Assets.svgs.bin.path),
      title: l10n.kRemoveCardTitle,
      message: l10n.kRemoveCardMessage,
      confirmLabel: l10n.kRemove,
      cancelLabel: l10n.kCancel,
    );
    if (confirmed) cubit.remove(card.id);
  }
}
