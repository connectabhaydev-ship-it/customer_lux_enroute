import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/hourly_settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/fake_booking_repository.dart';
import '../../../../support/in_memory_hydrated_storage.dart';

void main() {
  late FakeBookingRepository repo;

  HourlySettingsCubit cubit() =>
      HourlySettingsCubit(bookingUseCase: BookingUseCase(repo));

  setUp(() {
    HydratedBloc.storage = InMemoryHydratedStorage();
    repo = FakeBookingRepository();
  });

  test('no cache: fetches on the first open', () async {
    final c = cubit();
    await c.open();
    expect(repo.hourlySettingsLoads, 1);
    expect(c.state.settings, fakeHourlySettings);
    expect(c.state.opensSinceFetch, 0);
    await c.close();
  });

  test('cached: restores, then refreshes only on every 5th open', () async {
    final first = cubit();
    await first.open();
    await first.close();

    final c = cubit();
    expect(
      c.state.settings?.props,
      fakeHourlySettings.props,
      reason: 'restored',
    );
    for (var i = 1; i < AppConstants.hourlySettingsRefreshEvery; i++) {
      await c.open();
      expect(repo.hourlySettingsLoads, 1, reason: 'open $i uses the cache');
    }
    await c.open();
    expect(repo.hourlySettingsLoads, 2);
    expect(c.state.opensSinceFetch, 0);
    await c.close();
  });

  test('a failed fetch without cache toasts; with cache stays quiet', () async {
    repo.hourlySettings = null;
    final c = cubit();
    await c.open();
    expect(c.state.settings, isNull);
    expect(c.state.errorMessage, isNotNull);

    repo.hourlySettings = fakeHourlySettings;
    await c.fetch();
    expect(c.state.settings, fakeHourlySettings);
    expect(c.state.errorMessage, isNull);

    repo.hourlySettings = null;
    await c.fetch();
    expect(c.state.settings, fakeHourlySettings, reason: 'cache kept');
    expect(c.state.errorMessage, isNull);
    await c.close();
  });
}
