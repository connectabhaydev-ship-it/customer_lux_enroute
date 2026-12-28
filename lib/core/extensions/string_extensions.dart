import '../constants/app_constants.dart';
import '../constants/app_strings.dart';

extension StringX on String {
  /// An Apple "Hide My Email" relay address (forwards to the real inbox).
  bool get isAppleRelayEmail =>
      trim().toLowerCase().endsWith(AppConstants.appleRelayEmailDomain);

  /// A mobile number as the API expects it: trimmed, with one leading `+`
  /// (`15551234567` → `+15551234567`). The phone field accepts digits only.
  String get toApiMobile {
    final digits = trim();
    return digits.startsWith(AppStrings.phonePlus)
        ? digits
        : '${AppStrings.phonePlus}$digits';
  }

  /// API free text as a sentence: the first letter upper-case, the rest
  /// as sent (`bookings available` → `Bookings available`).
  String get sentenceCase {
    final text = trimLeft();
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }
}
