import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'fare_breakdown_item.dart';
import 'fare_breakdown_mixin.dart';
import 'fare_details.dart';

/// A trip's estimated fare on one vehicle
/// (`calculate/estimated/amount` → `data.estimates`).
@immutable
class FareEstimate extends Equatable with FareBreakdownMixin {
  const FareEstimate({
    required this.amount,
    this.breakdown = const [],
    this.totalDiscount = 0,
    this.details,
  });

  final num amount;
  final List<FareBreakdownItem> breakdown;
  final num totalDiscount;

  /// The itemised fare (`fareBreakdown`); null when the server didn't
  /// send it, then [breakdown] is shown.
  final FareDetails? details;

  @override
  FareDetails? get fareDetails => details;

  @override
  List<FareBreakdownItem> get fareItems => breakdown;

  @override
  num get fareAmount => amount;

  @override
  List<Object?> get props => [amount, breakdown, totalDiscount, details];
}
