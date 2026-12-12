import 'package:meta/meta.dart';

// Non-localized strings. User-facing text goes in the ARB files.
@immutable
abstract final class AppStrings {
  const AppStrings._();

  /// Placeholder shown in an empty OTP box.
  static const String otpPlaceholder = '—';

  /// Separator between inline links ("Terms of Service · Privacy Policy").
  static const String dotSeparator = '·';

  /// Shown when a value is missing (e.g. no user name).
  static const String emptyValue = '--';

  /// Cut-off mark for text drawn on a canvas (map labels).
  static const String ellipsis = '…';

  /// Masked card number before the last four digits.
  static const String maskedCardPrefix = 'xxxx-xxxx-xxxx-';

  /// Card lists: "•••• 4242", kept on one line (non-breaking space).
  static const String maskedCardShortPrefix = '••••\u00A0';

  /// Between digit groups in a card number or expiry (`1234-5678`, `12-2030`).
  static const String groupSeparator = '-';

  /// International prefix the API expects before a mobile number (`+1555…`).
  static const String phonePlus = '+';
}
