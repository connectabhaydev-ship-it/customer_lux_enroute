import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/hourly_settings.dart';
import '../bloc/hourly_settings_cubit.dart';

/// "3 hours include 60 miles"; just "3 hours" when no miles are included.
String hoursWithMiles(
  BuildContext context,
  num hours,
  HourlySettings? settings,
) {
  final l10n = context.l10n;
  final miles = settings?.includedMilesFor(hours) ?? 0;
  return miles > 0
      ? l10n.kHoursIncludeMiles(hours, miles)
      : l10n.kHoursOption(hours);
}

/// "Select Hours" sheet: the admin's hours (min → max by gap), [selected]
/// ticked. Null when closed; without settings yet, fetches them first (a
/// failure toasts and returns null). Needs a [HourlySettingsCubit] above.
Future<num?> pickBookedHours(BuildContext context, {num? selected}) async {
  final settings = context.read<HourlySettingsCubit>();
  if (settings.state.settings == null) await settings.fetch();
  final hourly = settings.state.settings;
  if (hourly == null || !context.mounted) return null;
  return AppOptionSheet.show<num>(
    context,
    title: context.l10n.kSelectHours,
    selected: selected,
    options: [
      for (final h in hourly.hourOptions)
        AppOption(
          value: h,
          label: hoursWithMiles(context, h, hourly),
          key: BookingWidgetKeys.hoursOption(h),
        ),
    ],
  );
}
