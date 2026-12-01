import 'package:flutter/material.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/context_extensions.dart';
import '../../validators/app_validators.dart';
import 'custom_form_field.dart';

/// Email field: "Email address" label, email icon, email keyboard and
/// autofill, validated with [AppValidators.email] unless [validator] is given.
class EmailField extends StatelessWidget {
  const EmailField({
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

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;

  /// Defaults to "Email address".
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
    label: label ?? context.l10n.kEmailAddress,
    hintText: hintText ?? context.l10n.kEnterYourEmail,
    prefixIcon: Assets.svgs.email.svg(colorFilter: _tint(context)),
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.email],
    validator: validator ?? AppValidators.email,
    onChanged: onChanged,
    onFieldSubmitted: onFieldSubmitted,
    enabled: enabled,
  );
}

ColorFilter _tint(BuildContext context) =>
    ColorFilter.mode(context.colors.onSurfaceVariant, BlendMode.srcIn);
