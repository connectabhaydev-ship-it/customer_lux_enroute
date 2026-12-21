import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_breakdown_item.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_details.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/fare_estimate.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/vehicle_option.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/vehicle_perks.dart';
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
      subtitle: 'Cadillac Escalade or similar',
      perks: VehiclePerks(
        freeWaitingMins: 15,
        freeCancellationMinutes: 90,
        meetAndGreetCharge: 15,
        hasWifi: true,
      ),
      perkTexts: ['15 minutes of free wait time', 'Free Internet'],
      estimate: FareEstimate(
        amount: 80,
        breakdown: [
          FareBreakdownItem(
            type: FareComponentType.baseFare,
            amount: 20,
            isCalculated: true,
          ),
          FareBreakdownItem(
            type: FareComponentType.pickDropDistance,
            amount: 60,
            isCalculated: true,
          ),
        ],
        details: FareDetails(
          total: 80,
          subtotal: 90,
          charges: [
            FareCharge(key: 'baseFare', label: 'Base fare', amount: 20),
            FareCharge(
              key: 'meetAndGreetService',
              label: 'Meet & Greet service',
              amount: 0,
              note: 'Included with SUV',
            ),
            FareCharge(key: 'distance', label: 'Distance', amount: 70),
          ],
          discounts: [
            FareCharge(key: 'couponDiscount', label: 'Coupon', amount: 10),
          ],
          totalDiscount: 10,
        ),
      ),
      currencyCode: 'USD',
    ),
  ];
}
