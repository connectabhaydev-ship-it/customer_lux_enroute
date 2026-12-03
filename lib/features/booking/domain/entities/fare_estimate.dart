import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'fare_breakdown_item.dart';

/// A trip's estimated fare on one vehicle
/// (`calculate/estimated/amount` → `data.estimates`).
@immutable
class FareEstimate extends Equatable {
  const FareEstimate({
    required this.amount,
    this.breakdown = const [],
    this.totalDiscount = 0,
  });

  final num amount;
  final List<FareBreakdownItem> breakdown;
  final num totalDiscount;

  @override
  List<Object?> get props => [amount, breakdown, totalDiscount];
}
