import 'package:meta/meta.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/vehicle_option.dart';
import 'vehicle_perks_model.dart';

/// A vehicle in `POST /api/vehicle/summary` → `data.vehicleList[]` and a
/// booking's `vehicleDetails` (id in `_id`), also the cached form (same
/// keys). The fare comes from `calculate/estimated/amount` per trip and is
/// never cached.
@immutable
class VehicleOptionModel extends VehicleOption {
  const VehicleOptionModel({
    required super.id,
    required super.name,
    required super.tagline,
    required super.currencyCode,
    super.subtitle,
    super.imageUrl,
    super.type,
    super.modes,
    super.passengerCapacity,
    super.luggageCapacity,
    super.minBookingHours,
    super.maxBookingHours,
    super.includedMilesPerHour,
    super.includedMiles,
    super.basePrice,
    super.hourlyPrice,
    super.additionalHourlyPrice,
    super.hourlyBookingDetails,
    super.pickDropPerMileCharge,
    super.pickDropPerMinuteCharge,
    super.pickDropMinCharge,
    super.freeWaitingMins,
    super.waitingChargesPerMin,
    super.perks,
    super.perkTexts,
    super.sortOrder,
    super.status,
    super.createdAt,
    super.insertedAt,
  });

  factory VehicleOptionModel.fromJson(Map<String, dynamic> json) {
    final mode = json['mode'];
    return VehicleOptionModel(
      id:
          JsonUtils.toText(json['vehicleId']) ??
          JsonUtils.toText(json['_id']) ??
          '',
      name: JsonUtils.toText(json['vehicleName']) ?? '',
      tagline: JsonUtils.toText(json['tag']) ?? '',
      currencyCode: AppConstants.currencyCode,
      subtitle: JsonUtils.toText(json['subtitle']),
      imageUrl: JsonUtils.toText(json['vehicleImage']),
      type: VehicleType.fromApi(JsonUtils.toText(json['vehicleType'])),
      modes: [
        if (mode is List)
          for (final type in BookingType.values)
            if (mode.contains(type.apiKey)) type,
      ],
      passengerCapacity: JsonUtils.toInt(json['passengerCapacity']),
      luggageCapacity: JsonUtils.toInt(json['luggageCapacity']),
      minBookingHours: JsonUtils.toNum(json['minBookingHours']),
      maxBookingHours: JsonUtils.toNum(json['maxBookingHours']),
      includedMilesPerHour: JsonUtils.toNum(json['includedMilesPerHour']),
      includedMiles: JsonUtils.toNum(json['includedMiles']),
      basePrice: JsonUtils.toNum(json['basePrice']),
      hourlyPrice: JsonUtils.toNum(json['hourlyPrice']),
      additionalHourlyPrice: JsonUtils.toNum(json['additionalHourlyPrice']),
      hourlyBookingDetails: JsonUtils.toText(json['hourlyBookingDetails']),
      pickDropPerMileCharge: JsonUtils.toNum(json['pickDropPerMileCharge']),
      pickDropPerMinuteCharge: JsonUtils.toNum(json['pickDropPerMinuteCharge']),
      pickDropMinCharge: JsonUtils.toNum(json['pickDropMinCharge']),
      freeWaitingMins: JsonUtils.toNum(json['freeWaitingMins']),
      waitingChargesPerMin: JsonUtils.toNum(json['waitingChargesPerMin']),
      perks: _perks(json),
      perkTexts: JsonUtils.toStringList(json['perkTexts']),
      sortOrder: JsonUtils.toInt(json['sortOrder']),
      status: JsonUtils.toText(json['status']),
      createdAt: JsonUtils.toDate(json['creationDate']),
      insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
    );
  }

  factory VehicleOptionModel.fromEntity(VehicleOption v) => VehicleOptionModel(
    id: v.id,
    name: v.name,
    tagline: v.tagline,
    currencyCode: v.currencyCode,
    subtitle: v.subtitle,
    imageUrl: v.imageUrl,
    type: v.type,
    modes: v.modes,
    passengerCapacity: v.passengerCapacity,
    luggageCapacity: v.luggageCapacity,
    minBookingHours: v.minBookingHours,
    maxBookingHours: v.maxBookingHours,
    includedMilesPerHour: v.includedMilesPerHour,
    includedMiles: v.includedMiles,
    basePrice: v.basePrice,
    hourlyPrice: v.hourlyPrice,
    additionalHourlyPrice: v.additionalHourlyPrice,
    hourlyBookingDetails: v.hourlyBookingDetails,
    pickDropPerMileCharge: v.pickDropPerMileCharge,
    pickDropPerMinuteCharge: v.pickDropPerMinuteCharge,
    pickDropMinCharge: v.pickDropMinCharge,
    freeWaitingMins: v.freeWaitingMins,
    waitingChargesPerMin: v.waitingChargesPerMin,
    perks: v.perks,
    perkTexts: v.perkTexts,
    sortOrder: v.sortOrder,
    status: v.status,
    createdAt: v.createdAt,
    insertedAt: v.insertedAt,
  );

  /// The cached form: API keys, no fare.
  Map<String, dynamic> toJson() => {
    'vehicleId': id,
    'vehicleName': name,
    'tag': tagline,
    'subtitle': ?subtitle,
    'vehicleImage': ?imageUrl,
    'vehicleType': ?type?.name,
    'mode': [for (final type in modes) type.apiKey],
    'passengerCapacity': ?passengerCapacity,
    'luggageCapacity': ?luggageCapacity,
    'minBookingHours': ?minBookingHours,
    'maxBookingHours': ?maxBookingHours,
    'includedMilesPerHour': ?includedMilesPerHour,
    'includedMiles': ?includedMiles,
    'basePrice': ?basePrice,
    'hourlyPrice': ?hourlyPrice,
    'additionalHourlyPrice': ?additionalHourlyPrice,
    'hourlyBookingDetails': ?hourlyBookingDetails,
    'pickDropPerMileCharge': ?pickDropPerMileCharge,
    'pickDropPerMinuteCharge': ?pickDropPerMinuteCharge,
    'pickDropMinCharge': ?pickDropMinCharge,
    'freeWaitingMins': ?freeWaitingMins,
    'waitingChargesPerMin': ?waitingChargesPerMin,
    'perks': ?switch (perks) {
      final p? => VehiclePerksModel.fromEntity(p).toJson(),
      null => null,
    },
    'perkTexts': perkTexts,
    'sortOrder': ?sortOrder,
    'status': ?status,
    'creationDate': ?createdAt?.toUtc().toIso8601String(),
    'insertDate': ?_epoch(insertedAt),
  };

  /// `perks`, falling back to the same flags the API also sends at the
  /// vehicle's top level (`hasWifi`, `allInclusiveRates`,
  /// `professionalChauffeur`) when `perks` omits them or is missing.
  static VehiclePerksModel? _perks(Map<String, dynamic> json) {
    final perks = JsonUtils.toMap(json['perks']);
    final flags = {
      for (final key in _topLevelPerkFlags)
        if (json[key] != null) key: json[key],
    };
    if (perks == null && flags.isEmpty) return null;
    return VehiclePerksModel.fromJson({...flags, ...?perks});
  }

  static const _topLevelPerkFlags = [
    'hasWifi',
    'allInclusiveRates',
    'professionalChauffeur',
  ];

  static int? _epoch(DateTime? at) =>
      at == null ? null : JsonUtils.toEpochSeconds(at);
}
