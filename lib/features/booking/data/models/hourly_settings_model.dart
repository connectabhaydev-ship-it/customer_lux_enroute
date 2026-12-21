import 'package:meta/meta.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/hourly_settings.dart';

/// `GET /api/settings/hourly` → `data`:
/// `{ minBookingHours, maxBookingHours, hourGap, includedMilesPerHour }`.
/// Also the cached shape ([toJson]).
@immutable
class HourlySettingsModel extends HourlySettings {
  const HourlySettingsModel({
    required super.minBookingHours,
    required super.maxBookingHours,
    required super.hourGap,
    required super.includedMilesPerHour,
  });

  /// Throws [DataFormatException] when the hour range is missing: the
  /// picker can't be built without it.
  factory HourlySettingsModel.fromJson(Map<String, dynamic> json) {
    final min = JsonUtils.toNum(json['minBookingHours']);
    final max = JsonUtils.toNum(json['maxBookingHours']);
    final gap = JsonUtils.toNum(json['hourGap']);
    if (min == null || max == null || gap == null) {
      throw DataFormatException(appL10n.kErrorDataFormat);
    }
    return HourlySettingsModel(
      minBookingHours: min,
      maxBookingHours: max,
      hourGap: gap,
      includedMilesPerHour: JsonUtils.toNum(json['includedMilesPerHour']) ?? 0,
    );
  }

  factory HourlySettingsModel.fromEntity(HourlySettings s) =>
      HourlySettingsModel(
        minBookingHours: s.minBookingHours,
        maxBookingHours: s.maxBookingHours,
        hourGap: s.hourGap,
        includedMilesPerHour: s.includedMilesPerHour,
      );

  Map<String, dynamic> toJson() => {
    'minBookingHours': minBookingHours,
    'maxBookingHours': maxBookingHours,
    'hourGap': hourGap,
    'includedMilesPerHour': includedMilesPerHour,
  };
}
