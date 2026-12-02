import 'package:meta/meta.dart';

import '../../domain/entities/vehicle_option.dart';

// TODO(booking): remove this file (and its use in ChooseVehicleCubit) once
// the fare / vehicle API is wired.
/// Sample vehicles and distance to see Choose your Ride before the API
/// exists. Used in debug builds only.
@immutable
abstract final class FakeVehicleOptions {
  const FakeVehicleOptions._();

  static const double distanceKm = 3.4;

  static const List<VehicleOption> options = [
    VehicleOption(
      id: 'fake-sedan',
      name: 'Sedan',
      tagline: '(Everyday comfort)',
      fare: 70.99,
      currencyCode: 'USD',
      isEstimate: true,
    ),
    VehicleOption(
      id: 'fake-suv',
      name: 'SUV',
      tagline: 'Affordable, SUV journey',
      fare: 80,
      currencyCode: 'USD',
    ),
  ];
}
