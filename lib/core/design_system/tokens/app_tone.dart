import 'package:flutter/material.dart';

/// Semantic colour of statuses and banners, mapped onto the stylesheet
/// palette through the theme. (The palette has no blue/info colour.)
enum AppTone {
  /// Gray: pending, informational.
  neutral,

  /// Green: completed, confirmed.
  success,

  /// Yellow: waiting, needs attention.
  warning,

  /// Red: cancelled, failed.
  error;

  Color color(ColorScheme colors) => switch (this) {
    AppTone.neutral => colors.onSurfaceVariant,
    AppTone.success => colors.secondary,
    AppTone.warning => colors.tertiary,
    AppTone.error => colors.error,
  };
}
