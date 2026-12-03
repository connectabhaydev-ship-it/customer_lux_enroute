import 'package:customer_lux_enroute/features/booking/domain/entities/fare_estimate.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/vehicle_option.dart';
import 'package:meta/meta.dart';

/// Sample vehicles and distance for booking widget tests.
@immutable
abstract final class FakeVehicleOptions {
  const FakeVehicleOptions._();

  static const double distanceKm = 3.4;

  static const List<VehicleOption> options = [
    VehicleOption(
      id: 'fake-sedan',
      name: 'Sedan',
      tagline: '(Everyday comfort)',
      estimate: FareEstimate(amount: 70.99),
      currencyCode: 'USD',
    ),
    VehicleOption(
      id: 'fake-suv',
      name: 'SUV',
      tagline: 'Affordable, SUV journey',
      estimate: FareEstimate(amount: 80),
      currencyCode: 'USD',
    ),
  ];
}
