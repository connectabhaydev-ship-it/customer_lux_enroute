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
}
