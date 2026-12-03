import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// One line of a fare breakdown (`amountBreakdown[]`).
@immutable
class FareBreakdownItem extends Equatable {
  const FareBreakdownItem({
    required this.amount,
    this.type,
    this.isCalculated = false,
    this.timeTakenMins,
    this.milesCovered,
    this.totalAmount,
    this.percentage,
    this.unit,
    this.perUnitCharge,
    this.consumedUnits,
  });

  /// Null when the server sent an unknown type.
  final FareComponentType? type;

  /// Negative for discounts.
  final num amount;

  /// Whether [amount] is added to the total; a minimum-fare line is sent
  /// with `false` when the metered fare is used instead, and vice versa.
  final bool isCalculated;

  /// Trip time and distance the line was priced on (distance lines only).
  final num? timeTakenMins;
  final num? milesCovered;

  /// Percentage lines (cancellation charges): the amount the percentage
  /// applies to, the percentage, and its `unit` (`percentage`, or `mile` on
  /// metered lines; the API doc lists no values).
  final num? totalAmount;
  final num? percentage;
  final String? unit;

  /// Metered lines (`pickDropDistance`): price per [unit] (`mile`) and the
  /// units charged.
  final num? perUnitCharge;
  final num? consumedUnits;

  @override
  List<Object?> get props => [
    type,
    amount,
    isCalculated,
    timeTakenMins,
    milesCovered,
    totalAmount,
    percentage,
    unit,
    perUnitCharge,
    consumedUnits,
  ];
}
