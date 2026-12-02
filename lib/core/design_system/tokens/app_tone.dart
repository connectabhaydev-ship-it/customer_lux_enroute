import 'package:flutter/material.dart';

/// Semantic colour of statuses and banners, mapped onto the stylesheet
/// palette through the theme. No extra colours: trip statuses use these four
/// (assigned = neutral, pending = warning, completed = success, cancelled = error).
enum AppTone {
  /// Gray: driver pending, informational.
  neutral,

  /// Driver assigned.
  // TODO(color): the design uses blue, which isn't in the stylesheet yet; gray until it's added.
  info,

  /// Green: completed, confirmed.
  success,

  /// Yellow: pending (e.g. driver pending), needs attention.
  warning,

  /// Red: cancelled, failed.
  error;

  Color color(ColorScheme colors) => switch (this) {
    AppTone.neutral || AppTone.info => colors.onSurfaceVariant,
    AppTone.success => colors.secondary,
    AppTone.warning => colors.tertiary,
    AppTone.error => colors.error,
  };
}
