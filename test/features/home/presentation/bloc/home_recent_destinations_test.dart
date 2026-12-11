import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/home/presentation/bloc/home_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/auth_test_harness.dart';
import '../../../../support/fake_booking_repository.dart';
import '../../../../support/fake_map_services.dart';
import '../../../../support/in_memory_hydrated_storage.dart';

void main() {
  const jfk = PlaceAddress(
    placeId: 'jfk',
    name: 'JFK Airport',
    address: 'Queens',
    point: GeoPoint(40.64, -73.77),
  );

  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  test('Home loads recents and follows saves and removals', () async {
    final bookings = BookingUseCase(FakeBookingRepository());
    final cubit = HomeCubit(
      authUseCase: AuthUseCase(RecordingAuthRepository()),
      locationService: FakeLocationService(),
      bookingUseCase: bookings,
      mapsService: FakeMapsService(),
    );
    await cubit.loadRecent();
    expect(cubit.state.recent, isEmpty);

    await bookings.saveRecentDropOff(jfk);
    await pumpEventQueue();
    expect(cubit.state.recent, [jfk]);

    await cubit.removeRecent(jfk);
    await pumpEventQueue();
    expect(cubit.state.recent, isEmpty);
    await cubit.close();
  });
}
