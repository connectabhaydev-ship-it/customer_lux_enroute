import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/constants.dart';
import 'pickup_date_time_state.dart';

/// Pickup date: a day from today on, then one of its time slots
/// ([AppConstants.pickupSlotInterval] apart, future ones only).
// cache: off — a one-off step of the booking form
class PickupDateTimeCubit extends Cubit<PickupDateTimeState> {
  PickupDateTimeCubit({DateTime Function() now = DateTime.now})
    : _now = now,
      super(_open(null, now()));

  final DateTime Function() _now;

  /// Opens on [initial] (if still possible), else the first free slot.
  void start(DateTime? initial) => emit(_open(initial, _now()));

  /// Shows [day]'s slots, keeping the chosen time of day when it's free.
  void selectDay(DateTime day) =>
      emit(_show(state.firstDate, _dateOnly(day), state.selected, _now()));

  void showMonth(DateTime month) => emit(state.copyWith(month: month));

  void selectSlot(DateTime at) => emit(state.copyWith(selected: at));

  static PickupDateTimeState _open(DateTime? initial, DateTime now) {
    final today = _dateOnly(now);
    final firstDate = _slotsFor(today, now).isEmpty
        ? DateTime(today.year, today.month, today.day + 1)
        : today;
    final day = initial == null || _dateOnly(initial).isBefore(firstDate)
        ? firstDate
        : _dateOnly(initial);
    return _show(firstDate, day, initial, now);
  }

  static PickupDateTimeState _show(
    DateTime firstDate,
    DateTime day,
    DateTime? prefer,
    DateTime now,
  ) {
    final slots = _slotsFor(day, now);
    final match = prefer == null
        ? null
        : slots
              .where((s) => s.hour == prefer.hour && s.minute == prefer.minute)
              .firstOrNull;
    return PickupDateTimeState(
      firstDate: firstDate,
      month: DateTime(day.year, day.month),
      day: day,
      slots: slots,
      selected: match ?? slots.firstOrNull,
    );
  }

  static List<DateTime> _slotsFor(DateTime day, DateTime now) {
    final step = AppConstants.pickupSlotInterval.inMinutes;
    return [
      for (var m = 0; m < Duration.minutesPerDay; m += step)
        DateTime(day.year, day.month, day.day, 0, m),
    ].where((s) => s.isAfter(now)).toList();
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
