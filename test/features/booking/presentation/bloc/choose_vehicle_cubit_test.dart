import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_draft.dart';
import 'package:customer_lux_enroute/features/booking/domain/use_cases/booking_use_case.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/choose_vehicle_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../support/fake_booking_repository.dart';
import '../../../../support/fake_map_services.dart';
import '../../../../support/in_memory_hydrated_storage.dart';

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  final draft = BookingDraft(
    type: BookingType.pointToPoint,
    pickup: const PlaceAddress(
      name: 'Home',
      address: '',
      point: FakeLocationService.here,
    ),
    dropOff: const PlaceAddress(
      name: 'TechHub',
      address: '',
      point: FakeLocationService.here,
    ),
    scheduledAt: DateTime(2026, 12, 24, 10),
  );

  test('loads the vehicles, selects the first and estimates fares', () async {
    final c = ChooseVehicleCubit(
      bookingUseCase: BookingUseCase(FakeBookingRepository()),
    );
    await c.load(draft);
    expect(c.state.apiStatus, ApiStatus.success);
    expect(c.state.estimating, isFalse);
    expect(c.state.selectedId, c.state.options.first.id);
    expect({
      for (final o in c.state.options) o.id: o.fare,
    }, FakeBookingRepository.fares);
    await c.close();
  });

  test('a failed vehicle load shows the error', () async {
    final c = ChooseVehicleCubit(
      bookingUseCase: BookingUseCase(
        FakeBookingRepository()..failure = Exception('offline'),
      ),
    );
    await c.load(draft);
    expect(c.state.apiStatus, ApiStatus.error);
    expect(c.state.options, isEmpty);
    expect(c.state.errorMessage, isNotEmpty);
    await c.close();
  });

  test('offline first: cached vehicles show at once and survive a failed '
      'refresh; the cache holds no fares', () async {
    final first = ChooseVehicleCubit(
      bookingUseCase: BookingUseCase(FakeBookingRepository()),
    );
    await first.load(draft);
    final cached = first.toJson(first.state)!;
    expect(cached['vehicles'], hasLength(2));
    expect('$cached', isNot(contains('70.99')));
    await first.close();

    // Reopened offline: the restored catalogue is shown, not a loader.
    final reopened = ChooseVehicleCubit(
      bookingUseCase: BookingUseCase(
        FakeBookingRepository()..failure = Exception('offline'),
      ),
    );
    expect(reopened.state.vehicles, hasLength(2));
    await reopened.load(draft);
    expect(reopened.state.options, hasLength(2));
    expect(reopened.state.apiStatus, ApiStatus.error);
    expect(reopened.state.errorMessage, isNotEmpty);
    await reopened.close();
  });
}
