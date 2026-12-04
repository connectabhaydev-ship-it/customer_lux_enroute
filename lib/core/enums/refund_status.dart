import '../design_system/design_system.dart';
import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// The refund after a cancellation (`refundStatus`). Only meaningful once a
/// booking is cancelled.
enum RefundStatus {
  /// Default: the booking isn't cancelled.
  noRefund('noRefund'),

  /// Cancelled without a fee; the whole hold was released.
  refunded('refunded'),

  /// Cancelled with a fee (`cancellationCharges`), so no full refund. Sent as
  /// `failed`, but it is not an error: show it as "cancellation fee
  /// charged". Whether the fee was collected is the booking's
  /// [TransactionStatus].
  feeCharged('failed');

  const RefundStatus(this.apiKey);

  final String apiKey;

  /// The API value, or null when unknown.
  static RefundStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.apiKey);
}

/// UI text for [RefundStatus].
extension RefundStatusX on RefundStatus {
  /// The refund the rider got: "No refund", "Full refund", or with a fee
  /// "Partial refund" when part of the fare ([refundAmount]) came back,
  /// else "No refund". The fee itself shows in the fare breakdown.
  String label(AppLocalizations l10n, {num? refundAmount}) => switch (this) {
    RefundStatus.noRefund => l10n.kNoRefund,
    RefundStatus.refunded => l10n.kFullRefund,
    RefundStatus.feeCharged =>
      (refundAmount ?? 0) > 0 ? l10n.kPartialRefund : l10n.kNoRefund,
  };

  /// Gray no refund, green full refund, yellow refund less a fee.
  AppTone get tone => switch (this) {
    RefundStatus.noRefund => AppTone.neutral,
    RefundStatus.refunded => AppTone.success,
    RefundStatus.feeCharged => AppTone.warning,
  };
}
