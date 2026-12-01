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

  // Payment cards
  /// Digit groups of a card number (`1234-5678-9012-3456`) and an expiry
  /// (`MM-YYYY`).
  static const List<int> cardNumberGroups = [4, 4, 4, 4];
  static const List<int> cardExpiryGroups = [2, 4];
  static const int cvvMinLength = 3;
  static const int cvvMaxLength = 4;
}
