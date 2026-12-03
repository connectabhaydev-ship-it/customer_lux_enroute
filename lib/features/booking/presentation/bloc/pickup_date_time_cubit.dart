import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../domain/entities/booking_window.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'pickup_date_time_state.dart';

/// Pickup date: a day within the booking window, then one of its time slots
/// ([AppConstants.pickupSlotInterval] apart). Offline-first: the server's
/// window is cached and, once stored, never fetched again (the server still
/// checks the time on booking; logout clears it). Until it is first fetched
/// (or if that fails) the app's own limits apply. Only the window is cached,
/// never the rider's choice.
class PickupDateTimeCubit extends HydratedCubit<PickupDateTimeState> {
  PickupDateTimeCubit({
    required BookingUseCase bookingUseCase,
    DateTime Function() now = DateTime.now,
  }) : _bookings = bookingUseCase,
       _now = now,
       super(_open(null, now(), null));

  final BookingUseCase _bookings;
  final DateTime Function() _now;

  static const BookingWindow _defaultWindow = BookingWindow(
    earliest: AppConstants.pickupMinLeadTime,
    latest: AppConstants.pickupMaxLeadTime,
  );

  /// The rider picked a day or slot before the server window arrived.
  bool _picked = false;

  BookingWindow? get _window => state.window;

  /// Opens on [initial] (if still possible), else the first free slot; with
  /// no stored window, fetches it once and applies it.
  Future<void> start(DateTime? initial) async {
    emit(_open(initial, _now(), _window));
    if (_window != null) return;
    final result = await _bookings.getBookingWindow();
    if (isClosed) return;
    result.fold(
      (e) =>
          AppLogger.warning('Booking window failed', tag: 'Booking', error: e),
      (window) =>
          emit(_open(_picked ? state.selected : initial, _now(), window)),
    );
  }

  /// Shows [day]'s slots, keeping the chosen time of day when it's free.
  void selectDay(DateTime day) {
    _picked = true;
    emit(
      _show(
        state.firstDate,
        state.lastDate,
        _dateOnly(day),
        state.selected,
        _now(),
        _window ?? _defaultWindow,
        _window,
      ),
    );
  }

  void showMonth(DateTime month) => emit(state.copyWith(month: month));

  void selectSlot(DateTime at) {
    _picked = true;
    emit(state.copyWith(selected: at));
  }

  static PickupDateTimeState _open(
    DateTime? initial,
    DateTime now,
    BookingWindow? stored,
  ) {
    final window = stored ?? _defaultWindow;
    final earliestDay = _dateOnly(now.add(window.earliest));
    final firstDate = _slotsFor(earliestDay, now, window).isEmpty
        ? DateTime(earliestDay.year, earliestDay.month, earliestDay.day + 1)
        : earliestDay;
    final lastDate = _dateOnly(now.add(window.latest));
    final wanted = initial == null ? firstDate : _dateOnly(initial);
    final day = wanted.isBefore(firstDate)
        ? firstDate
        : (wanted.isAfter(lastDate) ? lastDate : wanted);
    return _show(firstDate, lastDate, day, initial, now, window, stored);
  }

  static PickupDateTimeState _show(
    DateTime firstDate,
    DateTime lastDate,
    DateTime day,
    DateTime? prefer,
    DateTime now,
    BookingWindow window,
    BookingWindow? stored,
  ) {
    final slots = _slotsFor(day, now, window);
    final match = prefer == null
        ? null
        : slots
              .where((s) => s.hour == prefer.hour && s.minute == prefer.minute)
              .firstOrNull;
    return PickupDateTimeState(
      firstDate: firstDate,
      lastDate: lastDate,
      month: DateTime(day.year, day.month),
      day: day,
      slots: slots,
      selected: match ?? slots.firstOrNull,
      window: stored,
    );
  }

  /// [day]'s slots inside the window.
  static List<DateTime> _slotsFor(
    DateTime day,
    DateTime now,
    BookingWindow window,
  ) {
    final step = AppConstants.pickupSlotInterval.inMinutes;
    final earliest = now.add(window.earliest);
    final latest = now.add(window.latest);
    return [
      for (var m = 0; m < Duration.minutesPerDay; m += step)
        DateTime(day.year, day.month, day.day, 0, m),
    ].where((s) => !s.isBefore(earliest) && !s.isAfter(latest)).toList();
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Restores the stored window only; the form opens fresh.
  @override
  PickupDateTimeState? fromJson(Map<String, dynamic> json) {
    final (earliest, latest) = (json['earliestSeconds'], json['latestSeconds']);
    if (earliest is! int || latest is! int) return null;
    return _open(
      null,
      _now(),
      BookingWindow(
        earliest: Duration(seconds: earliest),
        latest: Duration(seconds: latest),
      ),
    );
  }

  @override
  Map<String, dynamic>? toJson(PickupDateTimeState state) {
    final window = state.window;
    return window == null
        ? null
        : {
            'earliestSeconds': window.earliest.inSeconds,
            'latestSeconds': window.latest.inSeconds,
          };
  }
}
