import 'package:material_ui/material_ui.dart';

import '../../tokens/app_radius.dart';
import '../../tokens/app_text_styles.dart';

/// Clock dial look for Flutter's `showTimePicker` (Pickup date): black hand
/// and selected hour/minute on the muted dial, matching the calendar.
@immutable
abstract final class CustomTimePickerTheme {
  const CustomTimePickerTheme._();

  static TimePickerThemeData light(ColorScheme colors) => TimePickerThemeData(
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.dialog),
    dialBackgroundColor: colors.surfaceContainer,
    dialHandColor: colors.primary,
    dialTextColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.onPrimary
          : colors.onSurface,
    ),
    hourMinuteColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.primary
          : colors.surfaceContainer,
    ),
    hourMinuteTextColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.onPrimary
          : colors.onSurface,
    ),
    dayPeriodColor: colors.primary,
    dayPeriodTextColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.onPrimary
          : colors.onSurface,
    ),
    dayPeriodBorderSide: BorderSide(color: colors.outlineVariant),
    entryModeIconColor: colors.onSurfaceVariant,
    helpTextStyle: AppTextStyles.body.copyWith(color: colors.onSurfaceVariant),
  );
}
