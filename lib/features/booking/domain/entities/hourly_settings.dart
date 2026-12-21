import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Admin's hourly booking settings (`GET /api/settings/hourly`): the hours
/// a ride can book and the miles included per hour. Admin can change them
/// at any time, so nothing here is hard-coded in the app.
@immutable
class HourlySettings extends Equatable {
  const HourlySettings({
    required this.minBookingHours,
    required this.maxBookingHours,
    required this.hourGap,
    required this.includedMilesPerHour,
  });

  /// Lowest minimum among active hourly vehicles (no `vehicleId` sent).
  final num minBookingHours;
  final num maxBookingHours;

  /// Step between offered hours (0.5 to 12).
  final num hourGap;

  /// Miles included for each booked hour (display only, never charged).
  final num includedMilesPerHour;

  /// Hours offered: [minBookingHours], then up by [hourGap] while
  /// ≤ [maxBookingHours]. Whole values come back as `int` (2, not 2.0).
  List<num> get hourOptions {
    if (hourGap <= 0) return [_clean(minBookingHours)];
    return [
      for (var i = 0; _step(i) <= maxBookingHours + _epsilon; i++)
        _clean(_step(i)),
    ];
  }

  /// Miles included for [hours].
  num includedMilesFor(num hours) => _clean(hours * includedMilesPerHour);

  num _step(int i) => minBookingHours + i * hourGap;

  /// Absorbs floating-point drift when stepping by a fractional gap.
  static const double _epsilon = 1e-9;

  /// Two decimals at most; whole numbers as `int`.
  static num _clean(num value) {
    final rounded = (value * 100).round() / 100;
    return rounded == rounded.roundToDouble() ? rounded.round() : rounded;
  }

  @override
  List<Object?> get props => [
    minBookingHours,
    maxBookingHours,
    hourGap,
    includedMilesPerHour,
  ];
}
