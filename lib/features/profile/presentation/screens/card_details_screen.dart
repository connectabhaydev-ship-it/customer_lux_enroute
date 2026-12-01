import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/validators/app_validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/payment_method_entity.dart';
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

  void _submit() {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // TODO(payment): send to the add-card / update-card API once it's
    // available, refresh the saved cards, then pop.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editable = !_readOnly;
    return AppScaffold(
      key: _adding
          ? ProfileWidgetKeys.addCardPage
          : _readOnly
          ? ProfileWidgetKeys.cardDetailsPage
          : ProfileWidgetKeys.editCardPage,
      appBar: AppAppBar(
        title: l10n.kPayment,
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
          : AppButton.primary(
              key: _adding
                  ? ProfileWidgetKeys.addCardSubmitButton
                  : ProfileWidgetKeys.editCardSaveButton,
              label: _adding ? l10n.kAddAccount : l10n.kSaveChanges,
              onPressed: _submit,
            ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSpacing.vGapLg,
            FieldTitle(l10n.kCardNumber),
            CustomFormField(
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
              // TODO(icon): card network logos (visa, mastercard, amex …) as
              // the suffix, picked by CardUtils.detect(_number.text).id.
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: _expiryFlex,
                  child: Column(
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
                  ),
                ),
                AppSpacing.hGapSm,
                Expanded(
                  flex: _cvvFlex,
                  child: Column(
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
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}
