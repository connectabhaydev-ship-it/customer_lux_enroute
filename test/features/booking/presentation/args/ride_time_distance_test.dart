import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/driving_route.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/booking_draft.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_details.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_estimate.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/vehicle_option.dart';
import 'package:customer_lux_enroute/features/booking/presentation/args/booking_trip.dart';
import 'package:customer_lux_enroute/features/booking/presentation/bloc/ride_estimate_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/fake_map_services.dart';

/// Ride Summary's time and distance: fare estimate → booking-form route →
/// a route fetched on the screen → hidden.
void main() {
  const a = PlaceAddress(name: 'A', address: 'a', point: GeoPoint(30.7, 76.7));
  const b = PlaceAddress(name: 'B', address: 'b', point: GeoPoint(30.8, 76.8));

  BookingDraft draft({
    int minutes = 0,
    double miles = 0,
    bool hourly = false,
  }) => BookingDraft(
    type: hourly ? BookingType.hourly : BookingType.pointToPoint,
    pickup: a,
    dropOff: hourly ? null : b,
    bookedHours: hourly ? 2 : null,
    scheduledAt: DateTime(2027),
    durationMinutes: minutes,
    distanceMiles: miles,
  );

  VehicleOption vehicle({FareTrip? trip}) => VehicleOption(
    id: 'v',
    name: 'Sedan',
    tagline: '',
    currencyCode: 'USD',
    estimate: FareEstimate(
      amount: 50,
      details: trip == null ? null : FareDetails(total: 50, trip: trip),
    ),
  );

  test('the fare estimate\'s trip wins over the app route', () {
    final trip = bookingTrip(
      draft: draft(minutes: 12, miles: 2),
      vehicle: vehicle(
        trip: const FareTrip(durationMins: 30.4, distanceMiles: 16.41),
      ),
    );
    expect(trip.durationMinutes, 30);
    expect(trip.distanceMiles, 16.41);
  });

  test('without an estimate trip, the booking-form route is used', () {
    final trip = bookingTrip(
      draft: draft(minutes: 12, miles: 2),
      vehicle: vehicle(),
    );
    expect(trip.durationMinutes, 12);
    expect(trip.distanceMiles, 2);
  });

  test('a missing value is fetched on the screen and filled in', () async {
    final cubit = RideEstimateCubit(mapsService: FakeMapsService());
    final noRoute = draft();
    await cubit.fillIn(bookingTrip(draft: noRoute, vehicle: vehicle()));
    final trip = bookingTrip(
      draft: noRoute.withRoute(cubit.state),
      vehicle: vehicle(),
    );
    expect(trip.durationMinutes, 12);
    expect(trip.distanceMiles, closeTo(2, 0.001));
    await cubit.close();
  });

  test('hourly or a failed route stays hidden (0)', () async {
    final hourly = RideEstimateCubit(mapsService: FakeMapsService());
    await hourly.fillIn(
      bookingTrip(draft: draft(hourly: true), vehicle: vehicle()),
    );
    expect(hourly.state, DrivingRoute.none);
    await hourly.close();

    final failing = RideEstimateCubit(mapsService: _FailingMaps());
    await failing.fillIn(bookingTrip(draft: draft(), vehicle: vehicle()));
    expect(failing.state, DrivingRoute.none);
    expect(draft().withRoute(failing.state).durationMinutes, 0);
    await failing.close();
  });
}

class _FailingMaps extends FakeMapsService {
  @override
  Future<DrivingRoute> route(GeoPoint from, GeoPoint to) =>
      Future.error(Exception('offline'));
}
