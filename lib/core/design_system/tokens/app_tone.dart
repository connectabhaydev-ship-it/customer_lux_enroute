import 'package:flutter/material.dart';

/// Semantic colour of statuses and banners, mapped onto the stylesheet
/// palette through the theme. No extra colours: trip statuses use these four
/// (assigned = neutral, pending = warning, completed = success, cancelled = error).
enum AppTone {
  /// Gray: driver assigned, informational.
  neutral,

  /// Green: completed, confirmed.
  success,

  /// Yellow: pending (e.g. driver pending), needs attention.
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
