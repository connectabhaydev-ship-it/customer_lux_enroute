import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/home/domain/entities/saved_place_entity.dart';
import 'package:customer_lux_enroute/features/home/presentation/bloc/home_cubit.dart';
import 'package:customer_lux_enroute/features/home/presentation/bloc/home_state.dart';
import 'package:customer_lux_enroute/features/home/presentation/screens/home_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_booking_repository.dart';

void main() {
  testWidgets('HomeWidgetKeys are wired', (tester) async {
    final repo = await setUpAuthScreens();
    getIt
      ..unregister<HomeCubit>()
      ..registerFactory(
        () => HomeCubit(
          authUseCase: AuthUseCase(repo),
          locationService: getIt(),
          bookingUseCase: BookingUseCase(
            FakeBookingRepository(
              recentDropOffs: const [
                PlaceAddress(
                  placeId: 'r1',
                  name: 'JFK Airport',
                  address: 'Queens',
                  point: GeoPoint(40.64, -73.77),
                ),
              ],
            ),
          ),
          initialState: const HomeState(
            savedPlaces: [
              SavedPlaceEntity(id: 'p1', name: 'Home', address: 'Address'),
            ],
          ),
        ),
      );
    await tester.pumpWidget(authApp(const HomeScreen()));
    // The drop-off hint cycles forever, so pump a fixed time, not settle.
    await tester.pump(AppMotion.textCycleInterval);

    for (final key in [
      HomeWidgetKeys.page,
      HomeWidgetKeys.greetingText,
      // TODO(notifications): re-add HomeWidgetKeys.notificationsButton when
      // the bell is shown again.
      HomeWidgetKeys.map,
      HomeWidgetKeys.whereToText,
      HomeWidgetKeys.dropOffField,
      HomeWidgetKeys.savedPlaceTile('p1'),
      HomeWidgetKeys.recentDestinationsText,
      HomeWidgetKeys.recentDestinationTile('r1'),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.textContaining('Test'), findsOneWidget);
  });
}
