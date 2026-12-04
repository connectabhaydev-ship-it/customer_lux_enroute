import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// The driver tip's payment (`transactionStatusForTip`). Not the same set as
/// [TransactionStatus]: it adds [notPaid].
enum TipStatus {
  /// Default: the rider hasn't rated or tipped yet.
  pending,

  /// The tip was charged.
  completed,

  /// Charging the tip failed.
  failure,

  /// The rider chose not to tip.
  notPaid;

  /// The API value, or null when unknown.
  static TipStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}

/// UI text for [TipStatus].
extension TipStatusX on TipStatus {
  /// "Pending", "Paid", "Failed", "No tip".
  String label(AppLocalizations l10n) => switch (this) {
    TipStatus.pending => l10n.kPaymentPending,
    TipStatus.completed => l10n.kPaymentPaid,
    TipStatus.failure => l10n.kPaymentFailed,
    TipStatus.notPaid => l10n.kNoTip,
  };
}
