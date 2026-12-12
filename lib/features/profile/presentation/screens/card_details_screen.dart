import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/validators/app_validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/add_card_param.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../bloc/add_card/add_card_cubit.dart';
import 'payment_screen.dart';

/// Add Card ([card] null, "Add Account"), Card Details (read-only, "Edit")
/// and Edit Card ([editing], "Save Changes") — one screen so the card form is
/// defined once. The card number can only be typed when adding; a saved card
/// shows its masked number.
class CardDetailsScreen extends StatefulWidget {
  const CardDetailsScreen({this.card, this.editing = false, super.key});

  static const String addRouteName = '${PaymentScreen.routeName}/$addPath';
  static const String routeName = '${PaymentScreen.routeName}/$path';
  static const String editRouteName = '$routeName/$editPath';

  /// Path segments, relative to the parent route.
  static const String addPath = 'add';
  static const String path = 'card';
  static const String editPath = 'edit';

  /// The saved card (passed as the route's `extra`); null adds a new one.
  final PaymentMethodEntity? card;
  final bool editing;

  @override
  State<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends State<CardDetailsScreen> {
  /// Width ratio of the expiry and CVV fields on one row.
  static const int _expiryFlex = 3;
  static const int _cvvFlex = 2;

  static const _numberFormatter = GroupedDigitsFormatter(
    AppConstants.cardNumberGroups,
  );
  static const _expiryFormatter = GroupedDigitsFormatter(
    AppConstants.cardExpiryGroups,
  );

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _number;
  late final TextEditingController _holderName;
  late final TextEditingController _expiry;
  final _cvv = TextEditingController();
  final _numberFocus = FocusNode();
  final _holderNameFocus = FocusNode();
  final _expiryFocus = FocusNode();
  final _cvvFocus = FocusNode();

  bool get _adding => widget.card == null;
  bool get _readOnly => !_adding && !widget.editing;

  @override
  void initState() {
    super.initState();
    final card = widget.card;
    final month = card?.expiryMonth;
    final year = card?.expiryYear;
    _number = TextEditingController(
      text: card == null ? null : '${AppStrings.maskedCardPrefix}${card.last4}',
    );
    _holderName = TextEditingController(text: card?.holderName);
    _expiry = TextEditingController(
      text: month == null || year == null
          ? null
          : _expiryFormatter.format('${month.toString().padLeft(2, '0')}$year'),
    );
  }

  @override
  void dispose() {
    _number.dispose();
    _holderName.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _numberFocus.dispose();
    _holderNameFocus.dispose();
    _expiryFocus.dispose();
    _cvvFocus.dispose();
    super.dispose();
  }

  void _openEdit() =>
      context.push(CardDetailsScreen.editRouteName, extra: widget.card);

  /// [context] is below the [AddCardCubit] provider.
  void _submit(BuildContext context) {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // TODO(payment): the cards API has no update endpoint; Edit Card can't
    // save until one exists.
    if (!_adding) return;
    final expiry = CardUtils.parseExpiry(_expiry.text);
    if (expiry == null) return;
    context.read<AddCardCubit>().addCard(
      AddCardParams(
        number: CardUtils.digitsOnly(_number.text),
        cvc: _cvv.text,
        expiryMonth: expiry.month,
        expiryYear: expiry.year,
        holderName: _holderName.text.trim(),
      ),
    );
  }

  /// Toasts the result; on success returns the [AddCardResult], so Payment
  /// adds the card without refetching the list.
  void _onStatus(BuildContext context, AddCardState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kCardAdded : message,
      );
      context.pop(state.result);
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AddCardCubit>(),
    child: BlocListener<AddCardCubit, AddCardState>(
      listenWhen: (a, b) => a != b,
      listener: _onStatus,
      child: Builder(builder: _buildPage),
    ),
  );

  Widget _buildPage(BuildContext context) {
    final l10n = context.l10n;
    final editable = !_readOnly;
    return AppScaffold(
      key: _adding
          ? ProfileWidgetKeys.addCardPage
          : _readOnly
          ? ProfileWidgetKeys.cardDetailsPage
          : ProfileWidgetKeys.editCardPage,
      appBar: AppAppBar(
        title: _adding ? l10n.kAddCard : l10n.kPayment,
        actions: [
          if (_readOnly)
            AppTextLink(
              key: ProfileWidgetKeys.cardDetailsEditButton,
              text: l10n.kEdit,
              onTap: _openEdit,
            ),
        ],
      ),
      scrollable: true,
      bottomAction: _readOnly
          ? null
          : BlocBuilder<AddCardCubit, AddCardState>(
              builder: (context, state) => AppButton.primary(
                key: _adding
                    ? ProfileWidgetKeys.addCardSubmitButton
                    : ProfileWidgetKeys.editCardSaveButton,
                label: _adding ? l10n.kAddCard : l10n.kSaveChanges,
                isLoading: state.apiStatus.isLoading,
                onPressed: () => _submit(context),
              ),
            ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldTitle(l10n.kCardNumber),
            // Network logo follows the typed number.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _number,
              builder: (context, value, _) {
                final network = CardUtils.detect(value.text);
                final logo = network == null
                    ? null
                    : CardScheme.fromName(network.id).logoPath;
                return CustomFormField(
                  key: ProfileWidgetKeys.cardDetailsNumberField,
                  controller: _number,
                  focusNode: _numberFocus,
                  nextFocusNode: _holderNameFocus,
                  hintText: l10n.kCardNumberHint,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.creditCardNumber],
                  inputFormatters: const [_numberFormatter],
                  validator: _adding ? AppValidators.cardNumber : null,
                  enabled: _adding,
                  suffixIcon: logo == null
                      ? null
                      : FieldIcon.trailing(logo, tint: false),
                );
              },
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kCardHolderName),
            CustomFormField(
              key: ProfileWidgetKeys.cardDetailsHolderNameField,
              controller: _holderName,
              focusNode: _holderNameFocus,
              nextFocusNode: _expiryFocus,
              hintText: l10n.kEnterCardHolderName,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.creditCardName],
              validator: AppValidators.cardHolderName,
              enabled: editable,
            ),
            AppSpacing.vGapMd,
            // Side by side; stacked below [AppBreakpoints.narrow] so the
            // fields and their errors keep a readable width.
            LayoutBuilder(
              builder: (context, constraints) {
                final expiry = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FieldTitle(l10n.kExpiryDate),
                    CustomFormField(
                      key: ProfileWidgetKeys.cardDetailsExpiryField,
                      controller: _expiry,
                      focusNode: _expiryFocus,
                      nextFocusNode: _cvvFocus,
                      hintText: l10n.kExpiryDateHint,
                      keyboardType: TextInputType.number,
                      autofillHints: const [
                        AutofillHints.creditCardExpirationDate,
                      ],
                      inputFormatters: const [_expiryFormatter],
                      validator: AppValidators.cardExpiry,
                      enabled: editable,
                    ),
                  ],
                );
                final cvv = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FieldTitle(l10n.kCvv),
                    CustomFormField(
                      key: ProfileWidgetKeys.cardDetailsCvvField,
                      controller: _cvv,
                      focusNode: _cvvFocus,
                      hintText: l10n.kCvvHint,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [
                        AutofillHints.creditCardSecurityCode,
                      ],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(
                          AppConstants.cvvMaxLength,
                        ),
                      ],
                      obscureText: true,
                      validator: (value) => AppValidators.cvv(
                        value,
                        cardNumber: _adding ? _number.text : null,
                      ),
                      enabled: editable,
                      onFieldSubmitted: (_) => _submit(context),
                    ),
                  ],
                );
                if (constraints.maxWidth < AppBreakpoints.narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [expiry, AppSpacing.vGapMd, cvv],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: _expiryFlex, child: expiry),
                    AppSpacing.hGapSm,
                    Expanded(flex: _cvvFlex, child: cvv),
                  ],
                );
              },
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}
