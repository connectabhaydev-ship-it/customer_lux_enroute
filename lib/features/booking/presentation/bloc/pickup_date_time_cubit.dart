import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../domain/entities/booking_window.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'pickup_date_time_state.dart';

/// Pickup date: a day within the booking window, then any time of day from
/// the clock picker. A time inside the minimum lead time ([isTooSoon]) is
/// refused by the screen with the "call to book" dialog. Offline-first: the
/// server's window is cached and, once stored, never fetched again (the
/// server still checks the time on booking; logout clears it). Until it is
/// first fetched (or if that fails) the app's own limits apply. Only the
/// window is cached, never the rider's choice.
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

  /// The rider picked a day or time before the server window arrived.
  bool _picked = false;

  BookingWindow? get _window => state.window;

  /// Opens on [initial] (if still possible), else the first bookable time;
  /// with no stored window, fetches it once and applies it.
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

  /// Moves to [day], keeping the chosen time of day when it's bookable there.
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

  /// Minimum time between now and a pickup (server window, else the app's).
  Duration get minLeadTime => (_window ?? _defaultWindow).earliest;

  /// Time the clock opens on: the chosen one, else the first bookable.
  DateTime get suggestedTime =>
      state.selected ?? _firstBookable(_now(), _window ?? _defaultWindow);

  /// [hour]:[minute] on the chosen day.
  DateTime timeOnDay(int hour, int minute) =>
      DateTime(state.day.year, state.day.month, state.day.day, hour, minute);

  /// [at] has already passed (today only): it can't be picked at all.
  bool isPast(DateTime at) => !at.isAfter(_now());

  /// [at] is sooner than [minLeadTime] from now, so it can't be booked here.
  bool isTooSoon(DateTime at) => _isTooSoon(at, _now(), minLeadTime);

  static bool _isTooSoon(DateTime at, DateTime now, Duration lead) =>
      at.isBefore(now.add(lead));

  void selectTime(DateTime at) {
    _picked = true;
    emit(state.copyWith(selected: at));
  }

  static PickupDateTimeState _open(
    DateTime? initial,
    DateTime now,
    BookingWindow? stored,
  ) {
    final window = stored ?? _defaultWindow;
    final firstDate = _dateOnly(now);
    final lastDate = _lastDay(now, window);
    final earliestDay = _dateOnly(_firstBookable(now, window));
    final wanted = initial == null ? earliestDay : _dateOnly(initial);
    final day = wanted.isBefore(firstDate)
        ? earliestDay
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
    final kept = prefer == null
        ? null
        : DateTime(day.year, day.month, day.day, prefer.hour, prefer.minute);
    final first = _firstBookable(now, window);
    // Kept time when bookable; else the first bookable time, on a later day
    // at the same time of day. Nothing on a day with no bookable time left
    // (the rider picks one and gets the dialog).
    final firstDay = _dateOnly(first);
    final selected = kept != null && !_isTooSoon(kept, now, window.earliest)
        ? kept
        : day == firstDay
        ? first
        : day.isAfter(firstDay)
        ? DateTime(day.year, day.month, day.day, first.hour, first.minute)
        : null;
    return PickupDateTimeState(
      firstDate: firstDate,
      lastDate: lastDate,
      month: DateTime(day.year, day.month),
      day: day,
      selected: selected,
      window: stored,
    );
  }

  /// First bookable time: now + the minimum lead time, rounded up to the
  /// next [AppConstants.pickupSlotInterval] (a tidy default, e.g. 12:30 PM).
  static DateTime _firstBookable(DateTime now, BookingWindow window) {
    final earliest = now.add(window.earliest);
    final step = AppConstants.pickupSlotInterval.inMinutes;
    final minutes = earliest.hour * Duration.minutesPerHour + earliest.minute;
    final exact =
        earliest.second == 0 &&
        earliest.millisecond == 0 &&
        earliest.microsecond == 0 &&
        minutes % step == 0;
    final rounded = exact ? minutes : (minutes ~/ step + 1) * step;
    return DateTime(earliest.year, earliest.month, earliest.day, 0, rounded);
  }

  /// Last day whose every time is still inside the window.
  static DateTime _lastDay(DateTime now, BookingWindow window) {
    final latest = now.add(window.latest);
    final day = _dateOnly(latest);
    return latest == day ? day : DateTime(day.year, day.month, day.day - 1);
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
