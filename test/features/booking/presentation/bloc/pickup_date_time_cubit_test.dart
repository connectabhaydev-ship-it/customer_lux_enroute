import 'package:customer_lux_enroute/features/booking/domain/entities/booking_window.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/pickup_date_time_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/fake_booking_repository.dart';
import '../../../../support/in_memory_hydrated_storage.dart';

void main() {
  final now = DateTime(2026, 7, 18, 10, 10);
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  PickupDateTimeCubit cubit(BookingWindow? window) => PickupDateTimeCubit(
    bookingUseCase: BookingUseCase(FakeBookingRepository(window: window)),
    now: () => now,
  );

  test('without the server window: 2 hours to 60 days ahead', () async {
    final c = cubit(null);
    await c.start(null);
    expect(c.state.firstDate, DateTime(2026, 7, 18));
    expect(c.state.lastDate, DateTime(2026, 9, 16));
    expect(c.state.selected, DateTime(2026, 7, 18, 12, 30));
    await c.close();
  });

  test('the server window moves the first slot and the last day', () async {
    final c = cubit(
      const BookingWindow(
        earliest: Duration(hours: 20),
        latest: Duration(days: 7),
      ),
    );
    await c.start(null);
    expect(c.state.firstDate, DateTime(2026, 7, 19));
    expect(c.state.lastDate, DateTime(2026, 7, 25));
    expect(c.state.selected, DateTime(2026, 7, 19, 6, 30));
    await c.close();
  });

  test('a stored window is used without calling the API again', () async {
    const window = BookingWindow(
      earliest: Duration(hours: 20),
      latest: Duration(days: 7),
    );
    final first = cubit(window);
    await first.start(null);
    expect(first.toJson(first.state), {
      'earliestSeconds': 72000,
      'latestSeconds': 604800,
    });
    await first.close();

    // Reopened: restored from storage, applied, and no API call.
    final bookings = FakeBookingRepository();
    final reopened = PickupDateTimeCubit(
      bookingUseCase: BookingUseCase(bookings),
      now: () => now,
    );
    await reopened.start(null);
    expect(bookings.windowLoads, 0);
    expect(reopened.state.window, window);
    expect(reopened.state.lastDate, DateTime(2026, 7, 25));
    expect(reopened.state.selected, DateTime(2026, 7, 19, 6, 30));
    await reopened.close();
  });
}
