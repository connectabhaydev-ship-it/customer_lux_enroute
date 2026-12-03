import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/booking_window.dart';

/// Pickup date: the month shown, the chosen day, its time slots and the
/// chosen slot.
@immutable
class PickupDateTimeState extends Equatable {
  const PickupDateTimeState({
    required this.firstDate,
    required this.lastDate,
    required this.month,
    required this.day,
    this.slots = const [],
    this.selected,
    this.window,
  });

  /// Earliest day with a free slot in the booking window.
  final DateTime firstDate;

  /// Latest day a ride can be scheduled.
  final DateTime lastDate;

  /// First day of the month shown.
  final DateTime month;
  final DateTime day;

  /// Times left on [day] (today: only those past the minimum lead time).
  final List<DateTime> slots;

  /// Chosen pickup date and time.
  final DateTime? selected;

  /// The server's booking window (cached); null until first fetched, when
  /// the app's own limits apply.
  final BookingWindow? window;

  PickupDateTimeState copyWith({DateTime? month, DateTime? selected}) =>
      PickupDateTimeState(
        firstDate: firstDate,
        lastDate: lastDate,
        month: month ?? this.month,
        day: day,
        slots: slots,
        selected: selected ?? this.selected,
        window: window,
      );

  @override
  List<Object?> get props => [
    firstDate,
    lastDate,
    month,
    day,
    slots,
    selected,
    window,
  ];
}
