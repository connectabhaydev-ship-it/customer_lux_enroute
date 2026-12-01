import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/design_system.dart';

/// The app's text field (design: text fields): optional label above, then a
/// filled pill field with an optional leading icon. Styling comes from the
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
    this.label,
    this.hintText,
    this.prefixIcon,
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

  /// Shown above the field.
  final String? label;
  final String? hintText;

  /// Leading icon: a provided asset widget (tinted to the hint colour).
  final Widget? prefixIcon;
  final Widget? suffixIcon;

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
    final iconColor = theme.colorScheme.onSurfaceVariant;

    Widget? icon(Widget? child) => child == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.mlg,
              end: AppSpacing.smd,
            ),
            child: IconTheme(
              data: IconThemeData(color: iconColor, size: AppSizes.iconMd),
              child: SizedBox.square(dimension: AppSizes.iconMd, child: child),
            ),
          );

    final field = TextFormField(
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
      style: AppTextStyles.body.copyWith(color: theme.colorScheme.onSurface),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: icon(prefixIcon),
        prefixIconConstraints: const BoxConstraints(
          minHeight: AppSizes.minTouchTarget,
        ),
        suffixIcon: suffixIcon,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.mlg,
          vertical: AppSpacing.md,
        ),
      ),
    );

    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label!,
          style: AppTextStyles.body.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        AppSpacing.vGapSm,
        field,
      ],
    );
  }
}
