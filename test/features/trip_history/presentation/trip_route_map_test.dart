import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_route_cubit.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/bloc/trip_route_state.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/widgets/trip_route_map.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/in_memory_hydrated_storage.dart';

const _pickup = GeoPoint(30.01, 76);
const _bend = GeoPoint(30.02, 76.05);
const _dropOff = GeoPoint(30.03, 76);
const _moved = GeoPoint(30.05, 76);
const _past = [TripStatus.completed, TripStatus.cancelled];

/// Routes with a bend (never a straight line); counts the calls.
class _CountingMaps extends FakeMapsService {
  int calls = 0;

  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) async {
    calls++;
    return DrivingRoute(points: [from, _bend, to]);
  }
}

TripEntity _trip(
  TripStatus status, {
  GeoPoint? pickup = _pickup,
  GeoPoint? dropOff = _dropOff,
}) => TripEntity(
  id: 't1',
  vehicleType: 'Sedan',
  durationMinutes: 10,
  distanceMiles: 5,
  fare: 20,
  currencyCode: 'USD',
  pickupAddress: 'A',
  dropOffAddress: 'B',
  scheduledAt: DateTime(2026, 12, 10),
  status: status,
  pickupPoint: pickup,
  dropOffPoint: dropOff,
);

void main() {
  late _CountingMaps maps;

  setUp(() {
    HydratedBloc.storage = InMemoryHydratedStorage();
    maps = _CountingMaps();
    if (getIt.isRegistered<TripRouteCubit>()) {
      getIt.unregister<TripRouteCubit>();
    }
    getIt.registerFactoryParam<TripRouteCubit, String, void>(
      (id, _) => TripRouteCubit(tripId: id, mapsService: maps),
    );
  });

  tearDown(() => getIt.unregister<TripRouteCubit>());

  /// Shows the map of [trip] (a new screen unless [reopen] is false) and
  /// returns the line it draws.
  Future<List<GeoPoint>> line(
    WidgetTester tester,
    TripEntity trip, {
    bool reopen = true,
  }) async {
    if (reopen) await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(authApp(Scaffold(body: TripRouteMap(trip: trip))));
    await tester.pumpAndSettle();
    return tester.widget<AppMap>(find.byType(AppMap)).route;
  }

  testWidgets('a past trip without a cached route draws a straight line and '
      'never calls the route API', (tester) async {
    for (final status in _past) {
      expect(await line(tester, _trip(status)), [_pickup, _dropOff]);
    }
    expect(maps.calls, 0);
  });

  testWidgets('an upcoming trip fetches its route once; past, it shows the '
      'cached one', (tester) async {
    const route = [_pickup, _bend, _dropOff];
    expect(await line(tester, _trip(TripStatus.driverPending)), route);
    for (final status in _past) {
      expect(await line(tester, _trip(status)), route);
    }
    expect(maps.calls, 1);
  });

  testWidgets('a trip that ends while its map is open makes no new call', (
    tester,
  ) async {
    await line(tester, _trip(TripStatus.onTrip));
    for (final status in _past) {
      expect(await line(tester, _trip(status), reopen: false), [
        _pickup,
        _bend,
        _dropOff,
      ]);
    }
    expect(maps.calls, 1);
  });

  testWidgets('a route cached for another pickup or drop-off is not shown', (
    tester,
  ) async {
    await line(tester, _trip(TripStatus.driverPending));
    for (final status in _past) {
      expect(await line(tester, _trip(status, dropOff: _moved)), [
        _pickup,
        _moved,
      ]);
      expect(await line(tester, _trip(status, pickup: _moved)), [
        _moved,
        _dropOff,
      ]);
    }
    expect(maps.calls, 1);
  });

  testWidgets('a rerouted route is joined to the pickup', (tester) async {
    const away = GeoPoint(30.02, 76.2);
    final cubit = TripRouteCubit(tripId: 't1', mapsService: maps);
    await cubit.track(_trip(TripStatus.onTrip), _pickup);
    for (var i = 0; i < TrackingConstants.offRouteFixes; i++) {
      await cubit.track(_trip(TripStatus.onTrip), away);
    }
    expect(maps.calls, 2);
    // The ride ends: Active Ride asks for nothing more.
    for (final status in _past) {
      await cubit.track(_trip(status), away);
    }
    await cubit.close();

    for (final status in _past) {
      expect(await line(tester, _trip(status)), [
        _pickup,
        away,
        _bend,
        _dropOff,
      ]);
    }
    expect(maps.calls, 2);
  });

  test('with only one end known there is no line', () {
    final state = TripRouteState(
      toDropOff: RouteProgress.start(const [_bend, _dropOff], to: _dropOff),
    );
    expect(state.pastRoute(null, _dropOff), isEmpty);
    expect(state.pastRoute(_pickup, null), isEmpty);
  });
}
