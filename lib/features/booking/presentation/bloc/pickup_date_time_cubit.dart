import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/services/logger_service/logger_service.dart';
import '../../domain/entities/booking_window.dart';
import '../../domain/use_cases/booking_use_case.dart';
import 'pickup_date_time_state.dart';

/// Pickup date: a day within the booking window, then any time of day from
/// the clock picker, starting on the current time. A time inside the minimum
/// lead time ([isTooSoon]) is refused on Schedule with the "call to book"
/// dialog. Offline-first: the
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
  DateTime get suggestedTime => state.selected ?? _nextMinute(_now());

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
    final kept = prefer == null
        ? null
        : DateTime(day.year, day.month, day.day, prefer.hour, prefer.minute);
    // Kept time unless it has passed; else the current time (next minute),
    // on another day at the same time of day. No lead time is added here:
    // Schedule shows the too-soon "Alert" when it is too close.
    final next = _nextMinute(now);
    final selected = kept != null && kept.isAfter(now)
        ? kept
        : DateTime(day.year, day.month, day.day, next.hour, next.minute);
    return PickupDateTimeState(
      firstDate: firstDate,
      lastDate: lastDate,
      month: DateTime(day.year, day.month),
      day: day,
      selected: selected,
      window: stored,
    );
  }

  /// The next whole minute after [now] (the default pickup time).
  static DateTime _nextMinute(DateTime now) =>
      DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);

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
