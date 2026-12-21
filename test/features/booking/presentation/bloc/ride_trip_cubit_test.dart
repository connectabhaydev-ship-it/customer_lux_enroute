import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_draft.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_estimate.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/ride_trip_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/fake_booking_repository.dart';
import '../../../../support/fake_map_services.dart';
import '../../../../support/fake_vehicle_options.dart';

void main() {
  const home = PlaceAddress(
    name: 'Home',
    address: '',
    point: FakeLocationService.here,
  );
  const office = PlaceAddress(
    name: 'Office',
    address: '',
    point: FakeLocationService.here,
  );
  final draft = BookingDraft(
    type: BookingType.pointToPoint,
    pickup: home,
    dropOff: office,
    scheduledAt: DateTime(2026, 12, 24, 10),
    durationMinutes: 20,
    distanceMiles: 5,
  );
  final suv = FakeVehicleOptions.options.firstWhere((o) => o.id == 'fake-suv');

  RideTripCubit cubit(FakeBookingRepository repo) => RideTripCubit(
    draft: draft,
    vehicle: suv.withEstimate(const FareEstimate(amount: 1)),
    bookingUseCase: BookingUseCase(repo),
  );

  test('new stops re-estimate the fare and drop the old route', () async {
    final c = cubit(FakeBookingRepository());
    await c.changeStops(office, home);
    expect(c.state.draft.pickup, office);
    expect(c.state.draft.dropOff, home);
    expect(c.state.draft.durationMinutes, 0);
    expect(c.state.fareStatus, ApiStatus.success);
    expect(c.state.vehicle.fare, FakeBookingRepository.fares['fake-suv']);
    await c.close();
  });

  test('unchanged stops keep the fare without a call', () async {
    final c = cubit(FakeBookingRepository()..failure = Exception('x'));
    await c.changeStops(home, office);
    expect(c.state.fareStatus, ApiStatus.initial);
    expect(c.state.vehicle.fare, 1);
    await c.close();
  });

  test('a new pickup time keeps the stops and re-estimates', () async {
    final c = cubit(FakeBookingRepository());
    final at = DateTime(2026, 12, 25, 9);
    await c.changeTime(at);
    expect(c.state.draft.scheduledAt, at);
    expect(c.state.draft.pickup, home);
    expect(c.state.fareStatus, ApiStatus.success);
    expect(c.state.vehicle.fare, FakeBookingRepository.fares['fake-suv']);
    await c.close();
  });

  test('new hours re-estimate; unchanged hours make no call', () async {
    final c = cubit(FakeBookingRepository());
    await c.changeHours(4);
    expect(c.state.draft.bookedHours, 4);
    expect(c.state.fareStatus, ApiStatus.success);
    await c.close();

    final same = cubit(FakeBookingRepository()..failure = Exception('x'));
    await same.changeTime(draft.scheduledAt);
    expect(same.state.fareStatus, ApiStatus.initial);
    await same.close();
  });

  test(
    'booster seat and meet & greet re-estimate; airport text does not',
    () async {
      final c = cubit(FakeBookingRepository());
      await c.setBoosterSeat(true);
      expect(c.state.draft.boosterSeat, isTrue);
      expect(c.state.fareStatus, ApiStatus.success);
      await c.setMeetAndGreet(true);
      expect(c.state.draft.meetAndGreet, isTrue);
      await c.close();

      final text = cubit(FakeBookingRepository()..failure = Exception('x'));
      text.setAirportDetails('T2', 'LX99');
      expect(text.state.draft.airportTerminal, 'T2');
      expect(text.state.draft.flightNumber, 'LX99');
      expect(text.state.fareStatus, ApiStatus.initial);
      await text.close();
    },
  );

  test('a failed estimate leaves no fare and shows the error', () async {
    final c = cubit(FakeBookingRepository()..failure = Exception('offline'));
    await c.changeStops(office, home);
    expect(c.state.fareStatus, ApiStatus.error);
    expect(c.state.fareMissing, isTrue);
    expect(c.state.errorMessage, isNotEmpty);
    await c.close();
  });
}
