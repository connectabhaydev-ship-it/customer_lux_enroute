import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/context_extensions.dart';
import '../../validators/app_validators.dart';
import 'custom_form_field.dart';

/// Phone number field: "Phone number" label, phone icon, phone keyboard,
/// digits only (max 15), autofill, validated with [AppValidators.mobile]
/// unless [validator] is given.
class PhoneField extends StatelessWidget {
  const PhoneField({
    this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.label,
    this.hintText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    super.key,
  });

  static const int maxDigits = 15;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final String? label;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) => CustomFormField(
    controller: controller,
    focusNode: focusNode,
    nextFocusNode: nextFocusNode,
    label: label ?? context.l10n.kPhoneNumber,
    hintText: hintText ?? context.l10n.kEnterYourPhone,
    prefixIcon: Assets.svgs.phone.svg(
      colorFilter: ColorFilter.mode(
        context.colors.onSurfaceVariant,
        BlendMode.srcIn,
      ),
    ),
    keyboardType: TextInputType.phone,
    autofillHints: const [AutofillHints.telephoneNumber],
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(maxDigits),
    ],
    validator: validator ?? AppValidators.mobile,
    onChanged: onChanged,
    onFieldSubmitted: onFieldSubmitted,
    enabled: enabled,
  );
}
