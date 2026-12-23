import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/booking_window.dart';

/// Pickup date: the month shown, the chosen day and the chosen time.
@immutable
class PickupDateTimeState extends Equatable {
  const PickupDateTimeState({
    required this.firstDate,
    required this.lastDate,
    required this.month,
    required this.day,
    this.selected,
    this.window,
  });

  /// Today (its times inside the minimum lead time show the dialog).
  final DateTime firstDate;

  /// Latest day a ride can be scheduled (every time on it is in the window).
  final DateTime lastDate;

  /// First day of the month shown.
  final DateTime month;
  final DateTime day;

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
        selected: selected ?? this.selected,
        window: window,
      );

  @override
  List<Object?> get props => [
    firstDate,
    lastDate,
    month,
    day,
    selected,
    window,
  ];
}
