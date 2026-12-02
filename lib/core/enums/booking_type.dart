import '../localization/l10n/app_localizations.dart';

/// How a ride is booked: point to point ("Pickup / Drop Off") or by the hour.
/// UI text: [BookingTypeX].
enum BookingType {
  pointToPoint,
  hourly;

  bool get isHourly => this == BookingType.hourly;
}

/// UI text for [BookingType].
extension BookingTypeX on BookingType {
  /// "Pickup / Drop Off", "Option for Hourly".
  String label(AppLocalizations l10n) => switch (this) {
    BookingType.pointToPoint => l10n.kPickupDropOff,
    BookingType.hourly => l10n.kOptionForHourly,
  };
}
