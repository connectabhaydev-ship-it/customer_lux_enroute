import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';

/// Tappable text (design: "Forgot password?", "Sign Up", "Edit",
/// "Change Phone Number", "Cancel"). Yellow by default.
class AppTextLink extends StatelessWidget {
  const AppTextLink({
    required this.text,
    required this.onTap,
    this.color,
    this.underline = false,
    this.style,
    super.key,
  });

  final String text;
  final VoidCallback? onTap;

  /// Defaults to the accent (`tertiary`, yellow). Use `colors.error` for red.
  final Color? color;
  final bool underline;

  /// Defaults to Small Text (14/500).
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final linkColor = color ?? context.colors.tertiary;
    return PressableContainer(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.vXs,
        child: Text(
          text,
          style: (style ?? context.text.labelLarge)?.copyWith(
            color: linkColor,
            decoration: underline ? TextDecoration.underline : null,
            decorationColor: linkColor,
          ),
        ),
      ),
    );
  }
}

/// Plain text followed by a link (design: "Don't have an account? Sign Up"),
/// both in Caption (12 / 400, letter spacing -0.5), centred.
/// Wraps onto two lines on narrow screens.
class AppRichTextLink extends StatelessWidget {
  const AppRichTextLink({
    required this.text,
    required this.linkText,
    required this.onTap,
    this.underline = true,
    super.key,
  });

  final String text;
  final String linkText;
  final VoidCallback? onTap;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodyMedium;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: style?.copyWith(color: context.colors.onSurface),
        ),
        AppTextLink(
          text: linkText,
          onTap: onTap,
          underline: underline,
          style: style,
        ),
      ],
    );
  }
}
