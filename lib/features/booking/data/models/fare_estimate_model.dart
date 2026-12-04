import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/fare_estimate.dart';
import 'fare_breakdown_item_model.dart';
import 'fare_details_model.dart';

/// `POST /api/booking/calculate/estimated/amount` → `data.estimates`.
@immutable
class FareEstimateModel extends FareEstimate {
  const FareEstimateModel({
    required super.amount,
    super.breakdown,
    super.totalDiscount,
    super.details,
  });

  /// Null when `amount` is missing (nothing to show).
  static FareEstimateModel? fromJson(Map<String, dynamic> json) {
    final amount = JsonUtils.toNum(json['amount']);
    if (amount == null) return null;
    return FareEstimateModel(
      amount: amount,
      breakdown: FareBreakdownItemModel.listFromJson(json['amountBreakdown']),
      totalDiscount: JsonUtils.toNum(json['totalDiscount']) ?? 0,
      details: FareDetailsModel.fromJson(json['fareBreakdown']),
    );
  }
}
