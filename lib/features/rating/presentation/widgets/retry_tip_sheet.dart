import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../profile/domain/entities/add_card_result.dart';
import '../../../profile/domain/entities/payment_method_entity.dart';
import '../../../profile/presentation/bloc/payment_methods/payment_methods_cubit.dart';
import '../../../profile/presentation/screens/card_details_screen.dart';
import '../../../profile/presentation/widgets/payment_card_picker.dart';

/// What the rider chose in [RetryTipSheet]. `cardId` is null when no saved
/// card could be shown: the server then uses the ride's card.
typedef RetryTipChoice = ({num tip, String? cardId});

/// Retry Tip: the amount (starts on the failed tip) and the card to pay with
/// (starts on the ride's card, else the default one), with Add card. Returns
/// the choice on "Pay Tip", or null when dismissed; it sends nothing itself.
class RetryTipSheet extends StatefulWidget {
  const RetryTipSheet({this.tip, this.cardId, super.key});

  final num? tip;
  final String? cardId;

  static Future<RetryTipChoice?> show(
    BuildContext context, {
    num? tip,
    String? cardId,
  }) => showModalBottomSheet<RetryTipChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider(
      create: (_) => getIt<PaymentMethodsCubit>()..load(),
      child: RetryTipSheet(
        key: RatingWidgetKeys.retryTipSheet,
        tip: tip,
        cardId: cardId,
      ),
    ),
  );

  @override
  State<RetryTipSheet> createState() => _RetryTipSheetState();
}

class _RetryTipSheetState extends State<RetryTipSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _amountController = TextEditingController(
    text: switch (widget.tip) {
      final tip? => NumberFormat('0.##').format(tip),
      null => null,
    },
  );
  final _amountFocus = FocusNode();

  /// The card tapped or just added; null until then.
  final _picked = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocus.dispose();
    _picked.dispose();
    super.dispose();
  }

  /// The picked card, else the ride's, else the default (listed first).
  String? _selected(List<PaymentMethodEntity> cards) {
    final ids = [for (final card in cards) card.id];
    return [
          _picked.value,
          widget.cardId,
        ].nonNulls.where(ids.contains).firstOrNull ??
        ids.firstOrNull;
  }

  Future<void> _addCard() async {
    context.unfocus();
    final cubit = context.read<PaymentMethodsCubit>();
    final result = await context.push<AddCardResult>(
      CardDetailsScreen.addRouteName,
    );
    if (result == null || !mounted) return;
    _picked.value = result.card?.id ?? _picked.value;
    await cubit.added(result.card);
  }

  void _pay() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final tip = num.tryParse(_amountController.text.trim());
    if (tip == null) return;
    final cards = context.read<PaymentMethodsCubit>().state.cards;
    Navigator.of(context).pop((tip: tip, cardId: _selected(cards)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    return Padding(
      // Keeps the field and button above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The modal sheet theme draws the drag handle above.
            Text(
              l10n.kRetryTip,
              style: text.titleMedium,
            ).withPadding(AppSpacing.screen),
            AppSpacing.vGapMd,
            Flexible(
              child: SingleChildScrollView(
                padding: AppSpacing.screen,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FieldTitle(l10n.kTipAmount),
                    Form(
                      key: _formKey,
                      child: CustomFormField(
                        key: RatingWidgetKeys.retryTipAmountField,
                        controller: _amountController,
                        focusNode: _amountFocus,
                        hintText: l10n.kTipAmount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.done,
                        inputFormatters: const [AmountInputFormatter()],
                        validator: AppValidators.tipAmount,
                      ),
                    ),
                    AppSpacing.vGapLg,
                    Row(
                      children: [
                        Expanded(
                          child: Text(l10n.kPayment, style: text.titleMedium),
                        ),
                        AppTextLink(
                          key: RatingWidgetKeys.retryTipAddCardLink,
                          text: l10n.kAddCard,
                          underline: true,
                          color: context.colors.tertiary,
                          onTap: _addCard,
                        ),
                      ],
                    ),
                    AppSpacing.vGapMd,
                    _cards(),
                    AppSpacing.vGapLg,
                  ],
                ),
              ),
            ),
            BlocSelector<PaymentMethodsCubit, PaymentMethodsState, bool>(
              selector: (state) => state.isFirstLoad,
              builder: (context, loading) => AppButton.primary(
                key: RatingWidgetKeys.retryTipPayButton,
                label: l10n.kPayTip,
                onPressed: loading ? null : _pay,
              ),
            ).withPadding(AppSpacing.screen),
            AppSpacing.vGapMd,
          ],
        ),
      ),
    );
  }

  Widget _cards() => BlocConsumer<PaymentMethodsCubit, PaymentMethodsState>(
    listenWhen: (a, b) =>
        b.errorMessage != null && b.errorMessage != a.errorMessage,
    listener: (_, state) => alertService.showErrorMessage(state.errorMessage!),
    buildWhen: (a, b) => a.cards != b.cards || a.isFirstLoad != b.isFirstLoad,
    builder: (context, state) => state.cards.isEmpty && !state.isFirstLoad
        ? Text(
            context.l10n.kTipUsesRideCard,
            key: RatingWidgetKeys.retryTipRideCardText,
            style: context.text.bodyMedium,
          )
        : ValueListenableBuilder<String?>(
            valueListenable: _picked,
            builder: (_, _, _) => PaymentCardPicker(
              cards: state.cards,
              selectedId: _selected(state.cards),
              onSelect: (id) => _picked.value = id,
              tileKey: RatingWidgetKeys.retryTipCardTile,
              loading: state.isFirstLoad,
            ),
          ),
  );
}
