import 'package:flutter/material.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../validators/app_validators.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';
import 'custom_form_field.dart';

/// Password field: "Password" label, lock icon, hidden text with an eye
/// toggle, password autofill. Validates with [AppValidators.loginPassword]
/// unless [validator] is given (use `AppValidators.password` on sign-up).
///
/// Confirm password: `PasswordField.confirm(passwordController: _password)`
/// uses the confirm label/hint, validates that it matches, and autofills as a
/// new password.
///
/// Visibility is widget-local visual state, so it lives in a [ValueNotifier]
/// (no setState — docs/project/rules.md → "State management").
class PasswordField extends StatefulWidget {
  const PasswordField({
    this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.label,
    this.hintText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.autofillHints = const [AutofillHints.password],
    this.enabled = true,
    super.key,
  }) : matchController = null;

  /// Confirm-password field: must equal [passwordController]'s text.
  const PasswordField.confirm({
    required TextEditingController passwordController,
    this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.label,
    this.hintText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.autofillHints = const [AutofillHints.newPassword],
    this.enabled = true,
    super.key,
  }) : matchController = passwordController;

  /// Set by [PasswordField.confirm]: the password this field must match.
  final TextEditingController? matchController;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final String? label;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  /// Use `[AutofillHints.newPassword]` on sign-up / reset screens.
  final Iterable<String> autofillHints;
  final bool enabled;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  final _obscured = ValueNotifier<bool>(true);

  bool get _isConfirm => widget.matchController != null;

  String? _defaultValidator(String? value) => _isConfirm
      ? AppValidators.confirmPassword(value, widget.matchController!.text)
      : AppValidators.loginPassword(value);

  @override
  void dispose() {
    _obscured.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tint = ColorFilter.mode(
      context.colors.onSurfaceVariant,
      BlendMode.srcIn,
    );
    return ValueListenableBuilder<bool>(
      valueListenable: _obscured,
      builder: (context, obscured, _) => CustomFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        nextFocusNode: widget.nextFocusNode,
        label:
            widget.label ??
            (_isConfirm ? l10n.kConfirmPassword : l10n.kPassword),
        hintText:
            widget.hintText ??
            (_isConfirm ? l10n.kEnterConfirmPassword : l10n.kEnterYourPassword),
        prefixIcon: Assets.svgs.lock.svg(colorFilter: tint),
        suffixIcon: PressableContainer(
          key: CommonWidgetKeys.passwordVisibilityToggle,
          onTap: () => _obscured.value = !obscured,
          semanticLabel: obscured ? l10n.kShowPassword : l10n.kHidePassword,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.smd,
              end: AppSpacing.mlg,
            ),
            child: SizedBox.square(
              dimension: AppSizes.iconMd,
              child: (obscured ? Assets.svgs.eyeSlash : Assets.svgs.eye).svg(
                colorFilter: tint,
              ),
            ),
          ),
        ),
        obscureText: obscured,
        keyboardType: TextInputType.visiblePassword,
        autofillHints: widget.autofillHints,
        validator: widget.validator ?? _defaultValidator,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onFieldSubmitted,
        enabled: widget.enabled,
      ),
    );
  }
}
