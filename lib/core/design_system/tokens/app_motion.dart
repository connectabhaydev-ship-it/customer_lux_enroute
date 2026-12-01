import 'package:flutter/material.dart';

/// Animation durations and curves — Material 3 motion tokens.
/// Aliases Flutter's [Durations] / [Easing] under intent-based names.
abstract final class AppMotion {
  // ── Durations ──

  /// Micro-interactions: ripple, press scale, switch thumb.
  static const Duration instant = Durations.short2; // 100 ms

  /// Small components changing state: checkbox, icon swap, fade.
  static const Duration fast = Durations.short4; // 200 ms

  /// Default for most transitions: expand/collapse, cross-fade.
  static const Duration normal = Durations.medium2; // 300 ms

  /// Larger surfaces entering/leaving: bottom sheet, dialog, page.
  static const Duration slow = Durations.medium4; // 400 ms

  /// Full-screen / emphasized transitions.
  static const Duration slower = Durations.long2; // 500 ms

  /// Shimmer / skeleton loop.
  static const Duration shimmer = Durations.extralong4; // 1000 ms

  /// Debounce for search-as-you-type.
  static const Duration searchDebounce = Duration(milliseconds: 400);

  // ── Curves ──

  /// Default for on-screen movement.
  static const Curve standard = Easing.standard;

  /// Elements entering the screen.
  static const Curve enter = Easing.emphasizedDecelerate;

  /// Elements leaving the screen.
  static const Curve exit = Easing.emphasizedAccelerate;

  static const Curve standardDecelerate = Easing.standardDecelerate;
  static const Curve standardAccelerate = Easing.standardAccelerate;
}
