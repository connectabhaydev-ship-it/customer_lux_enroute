import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// The card hold for a booking (`paymentStatus`). Missing on very old
/// bookings.
enum PaymentStatus {
  /// The estimate is held on the card. Also stays `hold` on a cancelled
  /// booking where nothing was charged (the hold is released but this isn't
  /// updated).
  hold('hold'),

  /// The fare or the cancellation fee was taken from the card. The API
  /// spells it `captureSuccessfull`.
  captured('captureSuccessfull'),

  /// Taking the fare or the cancellation fee failed; money is still owed.
  captureFailed('captureFailed');

  const PaymentStatus(this.apiKey);

  final String apiKey;

  /// The API value, or null when missing or unknown.
  static PaymentStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.apiKey);
}

/// UI text for [PaymentStatus].
extension PaymentStatusX on PaymentStatus {
  /// "On hold", "Paid", "Failed".
  String label(AppLocalizations l10n) => switch (this) {
    PaymentStatus.hold => l10n.kPaymentOnHold,
    PaymentStatus.captured => l10n.kPaymentPaid,
    PaymentStatus.captureFailed => l10n.kPaymentFailed,
  };
}
