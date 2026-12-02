import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Pickup date: the month shown, the chosen day, its time slots and the
/// chosen slot.
@immutable
class PickupDateTimeState extends Equatable {
  const PickupDateTimeState({
    required this.firstDate,
    required this.month,
    required this.day,
    this.slots = const [],
    this.selected,
  });

  /// Earliest day with a free slot (today, or tomorrow late at night).
  final DateTime firstDate;

  /// First day of the month shown.
  final DateTime month;
  final DateTime day;

  /// Times left on [day] (only future ones today).
  final List<DateTime> slots;

  /// Chosen pickup date and time.
  final DateTime? selected;

  PickupDateTimeState copyWith({DateTime? month, DateTime? selected}) =>
      PickupDateTimeState(
        firstDate: firstDate,
        month: month ?? this.month,
        day: day,
        slots: slots,
        selected: selected ?? this.selected,
      );

  @override
  List<Object?> get props => [firstDate, month, day, slots, selected];
}
