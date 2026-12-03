import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/fare_breakdown_item.dart';

/// An `amountBreakdown[]` item (fare estimate and booking).
@immutable
class FareBreakdownItemModel extends FareBreakdownItem {
  const FareBreakdownItemModel({
    required super.amount,
    super.type,
    super.isCalculated,
    super.timeTakenMins,
    super.milesCovered,
    super.totalAmount,
    super.percentage,
    super.unit,
    super.perUnitCharge,
    super.consumedUnits,
  });

  factory FareBreakdownItemModel.fromJson(Map<String, dynamic> json) =>
      FareBreakdownItemModel(
        type: FareComponentType.fromApi(json['type'] as String?),
        amount: JsonUtils.toNum(json['amount']) ?? 0,
        isCalculated: JsonUtils.toBool(json['isCalculated']),
        timeTakenMins: JsonUtils.toNum(json['timeTakenMins']),
        milesCovered: JsonUtils.toNum(json['milesCovered']),
        totalAmount: JsonUtils.toNum(json['totalAmount']),
        percentage: JsonUtils.toNum(json['cancellationChargesPercentage']),
        unit: JsonUtils.toText(json['unit']),
        perUnitCharge: JsonUtils.toNum(json['perUnitCharge']),
        consumedUnits: JsonUtils.toNum(json['consumedUnits']),
      );

  /// Every item of an `amountBreakdown` list.
  static List<FareBreakdownItem> listFromJson(Object? json) => [
    for (final item in JsonUtils.toMapList(json))
      FareBreakdownItemModel.fromJson(item),
  ];
}
