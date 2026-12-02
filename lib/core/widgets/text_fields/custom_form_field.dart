import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/design_system.dart';
import 'field_icon.dart';

/// The app's text field (design: text fields): a filled pill field with an optional leading icon. Styling comes from the
/// theme's `inputDecorationTheme`; specialised fields ([EmailField],
/// `PasswordField`) are built on it.
///
/// The screen owns [controller] and [focusNode] and disposes them
/// (docs/project/rules.md → "Focus nodes and controllers"). Pass [nextFocusNode] to move
/// to the next field on submit; the keyboard action then defaults to "next",
/// otherwise "done".
class CustomFormField extends StatelessWidget {
  const CustomFormField({
    this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.hintText,
    this.hint,
    this.contentPadding,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Focused when this field is submitted.
  final FocusNode? nextFocusNode;

  final String? hintText;

  /// A hint widget instead of [hintText] (e.g. `AnimatedHintField`'s cycler),
  /// drawn in the theme's hint style and hidden once there's text.
  final Widget? hint;

  /// Overrides the theme padding (e.g. [AppSpacing.inputLg] for a tall field).
  final EdgeInsetsGeometry? contentPadding;

  /// Leading icon asset path (drawn by [FieldIcon]).
  final String? prefixIcon;

  /// Custom leading widget (e.g. the phone country code); wins over [prefixIcon].
  final Widget? prefix;

  /// Trailing icon, e.g. `FieldIcon.trailing(path, onTap: …)`.
  final FieldIcon? suffixIcon;

  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int? maxLines;
  final int? maxLength;

  void _submitted(String value) {
    nextFocusNode?.requestFocus();
    onFieldSubmitted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: _submitted,
      onTap: onTap,
      keyboardType: keyboardType,
      textInputAction:
          textInputAction ??
          (nextFocusNode != null ? TextInputAction.next : TextInputAction.done),
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      obscureText: obscureText,
      readOnly: readOnly,
      enabled: enabled,
      maxLines: obscureText ? 1 : maxLines,
      maxLength: maxLength,
      style: AppTextStyles.input.copyWith(color: theme.colorScheme.onSurface),
      decoration: InputDecoration(
        hintText: hintText,
        contentPadding: contentPadding,
        hint: hint == null
            ? null
            : DefaultTextStyle.merge(
                style: theme.inputDecorationTheme.hintStyle,
                child: hint!,
              ),
        prefixIcon:
            prefix ??
            (prefixIcon == null ? null : FieldIcon.leading(prefixIcon!)),
        prefixIconConstraints: const BoxConstraints(
          minHeight: AppSizes.minTouchTarget,
          maxHeight: AppSizes.minTouchTarget,
        ),
        suffixIcon: suffixIcon,
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }
}
