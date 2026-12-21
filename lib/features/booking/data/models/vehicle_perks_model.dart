import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/vehicle_perks.dart';

/// A vehicle's `perks` object, also its cached form (same keys).
@immutable
class VehiclePerksModel extends VehiclePerks {
  const VehiclePerksModel({
    super.freeWaitingMins,
    super.airportFreeWaitingMins,
    super.freeCancellationMinutes,
    super.meetAndGreetCharge,
    super.isMeetAndGreetFree,
    super.hasWifi,
    super.allInclusiveRates,
    super.professionalChauffeur,
  });

  factory VehiclePerksModel.fromJson(Map<String, dynamic> json) =>
      VehiclePerksModel(
        freeWaitingMins: JsonUtils.toNum(json['freeWaitingMins']),
        airportFreeWaitingMins: JsonUtils.toNum(json['airportFreeWaitingMins']),
        freeCancellationMinutes: JsonUtils.toNum(
          json['freeCancellationMinutes'],
        ),
        meetAndGreetCharge: JsonUtils.toNum(json['meetAndGreetCharge']),
        isMeetAndGreetFree: JsonUtils.toBool(json['isMeetAndGreetFree']),
        hasWifi: JsonUtils.toBool(json['hasWifi']),
        allInclusiveRates: JsonUtils.toBool(json['allInclusiveRates']),
        professionalChauffeur: JsonUtils.toBool(json['professionalChauffeur']),
      );

  factory VehiclePerksModel.fromEntity(VehiclePerks p) => VehiclePerksModel(
    freeWaitingMins: p.freeWaitingMins,
    airportFreeWaitingMins: p.airportFreeWaitingMins,
    freeCancellationMinutes: p.freeCancellationMinutes,
    meetAndGreetCharge: p.meetAndGreetCharge,
    isMeetAndGreetFree: p.isMeetAndGreetFree,
    hasWifi: p.hasWifi,
    allInclusiveRates: p.allInclusiveRates,
    professionalChauffeur: p.professionalChauffeur,
  );

  Map<String, dynamic> toJson() => {
    'freeWaitingMins': ?freeWaitingMins,
    'airportFreeWaitingMins': ?airportFreeWaitingMins,
    'freeCancellationMinutes': ?freeCancellationMinutes,
    'meetAndGreetCharge': ?meetAndGreetCharge,
    'isMeetAndGreetFree': isMeetAndGreetFree,
    'hasWifi': hasWifi,
    'allInclusiveRates': allInclusiveRates,
    'professionalChauffeur': professionalChauffeur,
  };
}
