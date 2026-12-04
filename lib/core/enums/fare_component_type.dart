import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// A line of a fare breakdown (`amountBreakdown[].type`). Discounts are
/// sent as negative amounts.
enum FareComponentType {
  baseFare,
  pickDropDistance,
  pickDropMinimum,
  hourlyTime,
  airportBooking,
  meetAndGreetService,
  waitingCharges,
  couponDiscount,
  referralDiscount,
  cancellationCharges;

  /// The API value, or null when unknown.
  static FareComponentType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (t) => t.name);

  bool get isDiscount =>
      this == FareComponentType.couponDiscount ||
      this == FareComponentType.referralDiscount;
}

/// UI text for a fare breakdown line.
extension FareComponentTypeX on FareComponentType {
  String label(AppLocalizations l10n) => switch (this) {
    FareComponentType.baseFare => l10n.kBaseFare,
    FareComponentType.pickDropDistance => l10n.kDistanceFare,
    FareComponentType.pickDropMinimum => l10n.kMinimumFare,
    FareComponentType.hourlyTime => l10n.kHourlyFare,
    FareComponentType.airportBooking => l10n.kAirportFee,
    FareComponentType.meetAndGreetService => l10n.kMeetAndGreetService,
    FareComponentType.waitingCharges => l10n.kWaitingCharges,
    FareComponentType.couponDiscount => l10n.kCouponDiscount,
    FareComponentType.referralDiscount => l10n.kReferralDiscount,
    FareComponentType.cancellationCharges => l10n.kCancellationCharges,
  };
}
