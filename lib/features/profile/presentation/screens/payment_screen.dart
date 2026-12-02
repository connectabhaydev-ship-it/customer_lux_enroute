import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/widget_extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../bloc/payment_methods/payment_methods_cubit.dart';
import 'card_details_screen.dart';

/// Payment: saved cards (network, masked number, delete) and "+" to add one.
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  static const String routeName = '/profile/$path';

  /// Path segment, relative to the parent route.
  static const String path = 'payment';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<PaymentMethodsCubit>()..load(),
    child: BlocListener<PaymentMethodsCubit, PaymentMethodsState>(
      listenWhen: (a, b) =>
          (b.errorMessage != null && b.errorMessage != a.errorMessage) ||
          (b.successMessage != null && b.successMessage != a.successMessage),
      listener: _onMessage,
      child: const _PaymentView(),
    ),
  );

  void _onMessage(BuildContext context, PaymentMethodsState state) {
    final error = state.errorMessage;
    if (error != null) return alertService.showErrorMessage(error);
    final message = state.successMessage ?? '';
    alertService.showSuccessMessage(
      message.isEmpty ? context.l10n.kCardRemoved : message,
    );
  }
}

class _PaymentView extends StatelessWidget {
  const _PaymentView();

  /// Same-shaped rows shown as a skeleton during the first load.
  static final List<PaymentMethodEntity> _placeholders = List.unmodifiable([
    for (var i = 0; i < AppConstants.skeletonItemCount; i++)
      PaymentMethodEntity(id: '$i', maskedCard: AppStrings.maskedCardPrefix),
  ]);

  Future<void> _addCard(BuildContext context) async {
    final cubit = context.read<PaymentMethodsCubit>();
    final added = await context.push<bool>(CardDetailsScreen.addRouteName);
    if (added ?? false) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<PaymentMethodsCubit>().state;
    final cards = state.cards;
    final loading = state.isFirstLoad;
    return AppScaffold(
      key: ProfileWidgetKeys.paymentPage,
      appBar: AppAppBar(
        title: l10n.kPayment,
        // Design: "+" only when there are saved cards; the empty state has
        // its own "Add your card" button.
        actions: [
          if (cards.isNotEmpty)
            AppCircleButton(
              key: ProfileWidgetKeys.paymentAddButton,
              icon: UniversalImage(path: Assets.svgs.add.path),
              semanticLabel: l10n.kAddCard,
              onTap: () => _addCard(context),
            ),
        ],
      ),
      body: AppAnimatedSwitcher(
        child: cards.isEmpty && !loading
            ? AppEmptyState(
                key: ProfileWidgetKeys.paymentEmptyState,
                image: UniversalImage(path: Assets.images.noSavedCards.path),
                title: l10n.kNoSavedCards,
                message: l10n.kNoSavedCardsMessage,
                action: AppButton.primary(
                  key: ProfileWidgetKeys.paymentEmptyAddButton,
                  label: l10n.kAddYourCard,
                  onPressed: () => _addCard(context),
                ),
              )
            : _CardList(cards: loading ? _placeholders : cards)
                  .skeletonize(loading: loading),
      ),
    );
  }
}

class _CardList extends StatelessWidget {
  const _CardList({required this.cards});

  final List<PaymentMethodEntity> cards;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: AppSpacing.vLg,
    itemCount: cards.length,
    separatorBuilder: (_, _) => AppSpacing.vGapMd,
    itemBuilder: (context, i) => EntranceAnimation(
      delay: AppMotion.stagger(i),
      child: _CardTile(card: cards[i]),
    ),
  );
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card});

  final PaymentMethodEntity card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppTile(
      key: ProfileWidgetKeys.paymentCardTile(card.id),
      shape: AppTileShape.card,
      leadingSize: AppSizes.menuIconBox,
      onTap: () => context.push(CardDetailsScreen.routeName, extra: card),
      // TODO(icon): card network logos (visa, mastercard, amex, discover,
      // other), picked by card.scheme.
      leading: const AppIconBox(child: SizedBox.shrink()),
      title: card.scheme.label(context.l10n),
      subtitle: '${AppStrings.maskedCardPrefix}${card.last4}',
      trailing: PressableContainer(
        key: ProfileWidgetKeys.paymentCardDeleteButton(card.id),
        tooltip: context.l10n.kRemoveCard,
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
    if (cubit.state.deletingId != null) return;
    final confirmed = await AppDialog.show(
      context,
      icon: UniversalImage(path: Assets.svgs.bin.path),
      title: l10n.kRemoveCardTitle,
      message: l10n.kRemoveCardMessage,
      confirmLabel: l10n.kRemove,
      cancelLabel: l10n.kCancel,
    );
    if (confirmed) await cubit.remove(card.id);
  }
}
