import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/booking_window.dart';

/// `GET /api/booking/valid/time/range` → `data`:
/// `{ canScheduleAfterSeconds: "7200", canScheduleBeforeSeconds: " 5184000" }`
/// (strings). A missing value
/// falls back to the app's own limit.
@immutable
class BookingWindowModel extends BookingWindow {
  const BookingWindowModel({required super.earliest, required super.latest});

  factory BookingWindowModel.fromJson(Map<String, dynamic> json) =>
      BookingWindowModel(
        earliest:
            _seconds(json['canScheduleAfterSeconds']) ??
            AppConstants.pickupMinLeadTime,
        latest:
            _seconds(json['canScheduleBeforeSeconds']) ??
            AppConstants.pickupMaxLeadTime,
      );

  /// Seconds as a number or a numeric string (the API sends strings).
  static Duration? _seconds(Object? value) {
    final seconds = JsonUtils.toNum(value);
    return seconds == null || seconds < 0
        ? null
        : Duration(seconds: seconds.toInt());
  }
}
