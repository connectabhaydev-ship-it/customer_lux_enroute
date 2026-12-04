import '../design_system/design_system.dart';
import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// Whether a booking's payment is settled (`transactionStatus`).
enum TransactionStatus {
  /// Default: the ride isn't completed or cancelled yet.
  pending,

  /// The fare or cancellation fee was charged, or nothing was due (a $0 ride
  /// or a cancellation without a fee).
  completed,

  /// A charge was due but the card couldn't be charged (or there was no
  /// card); money is still owed.
  failure;

  /// The API value, or null when unknown.
  static TransactionStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}

/// UI text for [TransactionStatus].
extension TransactionStatusX on TransactionStatus {
  /// "Pending", "Paid", "Failed".
  String label(AppLocalizations l10n) => switch (this) {
    TransactionStatus.pending => l10n.kPaymentPending,
    TransactionStatus.completed => l10n.kPaymentPaid,
    TransactionStatus.failure => l10n.kPaymentFailed,
  };

  /// Yellow pending, green paid, red failed.
  AppTone get tone => switch (this) {
    TransactionStatus.pending => AppTone.warning,
    TransactionStatus.completed => AppTone.success,
    TransactionStatus.failure => AppTone.error,
  };
}
