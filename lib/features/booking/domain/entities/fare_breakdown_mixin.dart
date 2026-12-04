import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import 'fare_breakdown_item.dart';
import 'fare_details.dart';

/// The lines a fare shows (Ride Summary, Trip Details): the server's
/// itemised `fareBreakdown` when sent, else the `amountBreakdown` lines
/// added to the total. Mixed into everything that carries a fare
/// ([FareEstimate], [TripEntity]).
mixin FareBreakdownMixin {
  /// The itemised fare (`fareBreakdown`); null when not sent.
  FareDetails? get fareDetails;

  /// The older `amountBreakdown` lines.
  List<FareBreakdownItem> get fareItems;

  /// Total when [fareDetails] is absent.
  num get fareAmount;

  /// Whether there is any line to show.
  bool get hasFareBreakdown => fareDetails != null || fareItems.isNotEmpty;

  /// Charges with their labels: the server's, else labelled from the type
  /// (an unused minimum fare and unknown types are left out).
  List<FareCharge> fareCharges(AppLocalizations l10n) =>
      fareDetails?.charges ??
      [
        for (final item in fareItems)
          if (item.isCalculated && item.type != null)
            FareCharge(
              key: item.type!.name,
              label: item.type!.label(l10n),
              amount: item.amount,
            ),
      ];

  List<FareCharge> get fareDiscounts =>
      fareDetails?.discounts ?? const <FareCharge>[];

  /// Before discounts.
  num get fareSubtotal => fareDetails?.subtotal ?? fareAmount;

  num get fareTotal => fareDetails?.total ?? fareAmount;
}

/// A fare made of `amountBreakdown` lines only, e.g. the booked fare of a
/// cancelled trip, whose `fareBreakdown` is the cancellation bill.
@immutable
class LineItemFare with FareBreakdownMixin {
  const LineItemFare({required this.fareItems, required this.fareAmount});

  @override
  final List<FareBreakdownItem> fareItems;

  @override
  final num fareAmount;

  @override
  FareDetails? get fareDetails => null;
}
