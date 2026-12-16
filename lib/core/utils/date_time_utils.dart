import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

@immutable
abstract final class DateTimeUtils {
  const DateTimeUtils._();

  /// `65` → `01:05` (minutes:seconds), e.g. for an OTP resend timer.
  static String formatSeconds(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  /// Formats [date] with an `intl` [pattern] in [locale] (default: current Intl locale).
  /// Spaces inside the result are non-breaking, so a date or time never
  /// wraps mid-way ("3:00 / pm"); lines break only at the separators around it.
  static String format(DateTime date, String pattern, {String? locale}) =>
      DateFormat(pattern, locale).format(date).replaceAll(' ', _nbsp);

  static const String _nbsp = '\u00A0';

  /// Parses an ISO-8601 string to local time; null if invalid.
  static DateTime? tryParseLocal(String? value) =>
      value == null ? null : DateTime.tryParse(value)?.toLocal();

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
