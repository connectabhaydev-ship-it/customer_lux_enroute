import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/widget_extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/add_card_result.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../bloc/payment_methods/payment_methods_cubit.dart';
import 'card_details_screen.dart';

/// Payment: saved cards (network · funding, masked number, holder · expiry,
/// "Default" badge; long press for set as default / remove) and "+" to add
/// one.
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
    final action = state.successAction ?? PaymentCardAction.remove;
    alertService.showSuccessMessage(
      message.isEmpty ? action.successLabel(context.l10n) : message,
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
    final result = await context.push<AddCardResult>(
      CardDetailsScreen.addRouteName,
    );
    if (result == null) return;
    // The response carries the saved card: no list refetch.
    await cubit.added(result.card);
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
    final l10n = context.l10n;
    final funding = card.funding;
    return AppTile(
      key: ProfileWidgetKeys.paymentCardTile(card.id),
      shape: AppTileShape.card,
      leadingSize: AppSizes.menuIconBox,
      // TODO(icon): card network logos (visa, mastercard, amex, discover,
      // other), picked by card.scheme.
      leading: const AppIconBox(child: SizedBox.shrink()),
      title: funding == null
          ? card.scheme.label(l10n)
          : '${card.scheme.label(l10n)} ${AppStrings.dotSeparator} '
                '${funding.label(l10n)}',
      subtitle: '${AppStrings.maskedCardPrefix}${card.last4}',
      footer: _CardFooter(card: card),
      onLongPress: () => _showActions(context),
      titleBadge: card.isDefault
          ? AppToneBadge(
              key: ProfileWidgetKeys.paymentCardDefaultChip(card.id),
              label: l10n.kDefaultCard,
              tone: AppTone.warning,
            )
          : null,
    );
  }

  /// Long press: a dialog with "Set as default" and "Remove card". The
  /// default card has only "Remove", so it goes straight to the confirm.
  Future<void> _showActions(BuildContext context) async {
    if (card.isDefault) return _confirmRemove(context);
    final l10n = context.l10n;
    final cubit = context.read<PaymentMethodsCubit>();
    final choice = await AppDialog.choose(
      context,
      title: card.scheme.label(l10n),
      message: '${AppStrings.maskedCardPrefix}${card.last4}',
      confirmLabel: l10n.kSetAsDefault,
      secondaryLabel: l10n.kRemoveCard,
      confirmKey: ProfileWidgetKeys.paymentCardSetDefaultItem(card.id),
      secondaryKey: ProfileWidgetKeys.paymentCardDeleteButton(card.id),
    );
    if (!context.mounted) return;
    switch (choice) {
      case AppDialogResult.confirm:
        await cubit.setDefault(card.id);
      case AppDialogResult.secondary:
        await _confirmRemove(context);
      case null:
        break;
    }
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<PaymentMethodsCubit>();
    if (cubit.state.isBusy) return;
    // The Remove button shows a spinner until the delete completes.
    await AppDialog.show(
      context,
      icon: UniversalImage(path: Assets.svgs.bin.path),
      title: l10n.kRemoveCardTitle,
      message: l10n.kRemoveCardMessage,
      confirmLabel: l10n.kRemove,
      cancelLabel: l10n.kCancel,
      onConfirm: () => cubit.remove(card.id),
    );
  }
}

/// Holder name · "Expires 03-2030" (red "Expired …" once past). Null parts
/// are left out; nothing shows when both are missing.
class _CardFooter extends StatelessWidget {
  const _CardFooter({required this.card});

  final PaymentMethodEntity card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final style = context.text.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final holder = card.holderName?.trim() ?? '';
    final month = card.expiryMonth;
    final year = card.expiryYear;
    final expiry = month == null || year == null
        ? null
        : CardUtils.formatExpiry(month, year);
    final expired =
        month != null && year != null && CardUtils.isExpired(month, year);
    if (holder.isEmpty && expiry == null) return const SizedBox.shrink();
    return Row(
      children: [
        if (holder.isNotEmpty)
          Flexible(
            child: Text(
              holder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        if (holder.isNotEmpty && expiry != null) ...[
          AppSpacing.hGapXs,
          Text(AppStrings.dotSeparator, style: style),
          AppSpacing.hGapXs,
        ],
        if (expiry != null)
          Text(
            expired ? l10n.kCardExpiredOn(expiry) : l10n.kCardExpiresOn(expiry),
            style: expired ? style?.copyWith(color: colors.error) : style,
          ),
      ],
    );
  }
}
