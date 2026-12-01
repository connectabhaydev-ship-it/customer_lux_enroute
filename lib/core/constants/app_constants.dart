import 'package:flutter/widgets.dart';

/// Fixed, non-design values. App name comes from env (`EnvironmentConfig`).
@immutable
abstract final class AppConstants {
  const AppConstants._();

  // Pagination
  static const int defaultPage = 1;
  static const int defaultPageSize = 20;

  /// Distance from the bottom (px) at which the next page is requested.
  static const double scrollOffset = 100;

  static const ScrollPhysics defaultScrollPhysics = BouncingScrollPhysics();

  static const int otpLength = 6;

  /// Wait before "Resend code" is enabled, and the countdown tick.
  static const Duration otpResendWait = Duration(seconds: 30);
  static const Duration countdownTick = Duration(seconds: 1);
}
