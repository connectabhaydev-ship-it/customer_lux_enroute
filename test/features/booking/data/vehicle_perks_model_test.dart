import 'package:customer_lux_enroute/features/booking/data/models/vehicle_option_model.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/vehicle_perks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = <String, dynamic>{
    'vehicleId': 'v1',
    'vehicleName': 'First Class',
    'subtitle': 'Mercedes S class or similar',
    'passengerCapacity': '3',
    'luggageCapacity': '2',
    'perks': {
      'freeWaitingMins': 15,
      'airportFreeWaitingMins': 60,
      'freeCancellationMinutes': 90,
      'meetAndGreetCharge': 15,
      'isMeetAndGreetFree': false,
      'hasWifi': true,
      'allInclusiveRates': true,
      'professionalChauffeur': true,
    },
    'perkTexts': ['15 minutes of free wait time', 'Free Internet'],
  };

  test('parses subtitle and every perk', () {
    final v = VehicleOptionModel.fromJson(json);
    expect(v.subtitle, 'Mercedes S class or similar');
    expect(v.passengerCapacity, 3);
    // Field-by-field (the model and the entity differ in runtimeType).
    expect(
      v.perks?.props,
      const VehiclePerks(
        freeWaitingMins: 15,
        airportFreeWaitingMins: 60,
        freeCancellationMinutes: 90,
        meetAndGreetCharge: 15,
        hasWifi: true,
        allInclusiveRates: true,
        professionalChauffeur: true,
      ).props,
    );
  });

  test('cached form round-trips subtitle and perks', () {
    final v = VehicleOptionModel.fromJson(json);
    final back = VehicleOptionModel.fromJson(v.toJson());
    expect(back.subtitle, v.subtitle);
    expect(back.perks, v.perks);
    expect(back.perkTexts, v.perkTexts);
  });

  test('no perks sent → null', () {
    expect(
      VehicleOptionModel.fromJson(const {'vehicleId': 'v2'}).perks,
      isNull,
    );
  });

  test('perkTexts parsed in order; empty when not sent', () {
    expect(VehicleOptionModel.fromJson(json).perkTexts, [
      '15 minutes of free wait time',
      'Free Internet',
    ]);
    expect(
      VehicleOptionModel.fromJson(const {'vehicleId': 'v2'}).perkTexts,
      isEmpty,
    );
  });
}
