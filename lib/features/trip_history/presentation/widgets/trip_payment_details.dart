import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../profile/presentation/widgets/payment_card_tile.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_retry_tip_button.dart';

/// Trip Details' "Payment" section: the card, then only the statuses that
/// apply to the trip's stage. Upcoming → the card hold. Completed → the
/// fare's payment and the tip: its amount with the status under the label,
/// or the status alone without an amount (hidden while pending). Cancelled → the
/// refund (badge) and amount; with a fee, whether it was collected (badge;
/// the fee has its own section), then a banner: hold
/// released, or fee unpaid. A failed tip shows why in a banner, with
/// "Retry Tip" when the server allows it. Nothing
/// shows when there is no card, no status and no banner.
class TripPaymentDetails extends StatelessWidget {
  const TripPaymentDetails({required this.trip, super.key});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final card = trip.maskedCard;
    final scheme = trip.cardScheme ?? CardScheme.other;
    final rows = _rows(l10n);
    final banner = _banner(l10n);
    if ((card == null || card.isEmpty) && rows.isEmpty && banner == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSpacing.vGapLg,
        Text(l10n.kPayment, style: text.titleMedium),
        if (card != null && card.isNotEmpty) ...[
          AppSpacing.vGapMd,
          PaymentCardTile(
            key: TripHistoryWidgetKeys.detailsPaymentCardTile,
            scheme: scheme,
            borderRadius: AppRadius.tripCard,
            title: scheme.label(l10n),
            subtitle: card,
          ),
        ],
        if (rows.isNotEmpty) ...[
          AppSpacing.vGapMd,
          AppSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final row in rows) ...[
                  row,
                  if (row != rows.last) AppSpacing.vGapSmd,
                ],
              ],
            ),
          ),
        ],
        if (banner != null) ...[AppSpacing.vGapMd, banner],
        // TODO(tips): Retry Tip hidden while tipping is off.
        if (_tipFailed && trip.canRetryTip) ...[
          AppSpacing.vGapMd,
          TripRetryTipButton(trip: trip),
        ],
      ],
    );
  }

  /// A completed trip whose tip wasn't paid, with a reason or a retry.
  /// TODO(tips): always false while tipping is off (banner and Retry Tip
  /// hidden).
  bool get _tipFailed =>
      AppConstants.tipsEnabled &&
      trip.status == TripStatus.completed &&
      trip.tipStatus != TipStatus.completed &&
      (trip.canRetryTip || trip.tipFailureReason != null);

  /// Completed: the tip failed. Cancelled: the fee couldn't be charged, or
  /// the hold was released with nothing charged.
  Widget? _banner(AppLocalizations l10n) {
    if (_tipFailed) {
      return AppInfoBanner(
        key: TripHistoryWidgetKeys.detailsTipFailedBanner,
        tone: AppTone.error,
        title: l10n.kTipFailed,
        message: trip.tipFailureReason ?? l10n.kTipFailedMessage,
      );
    }
    if (trip.status != TripStatus.cancelled) return null;
    final feeCharged = trip.refundStatus == RefundStatus.feeCharged;
    if (feeCharged && trip.transactionStatus == TransactionStatus.failure) {
      return AppInfoBanner(
        key: TripHistoryWidgetKeys.detailsFeeUnpaidBanner,
        tone: AppTone.error,
        title: l10n.kCancellationFeeUnpaid,
        message: l10n.kCancellationFeeUnpaidMessage,
      );
    }
    if (!feeCharged &&
        (trip.holdReleased || trip.refundStatus == RefundStatus.refunded)) {
      return AppInfoBanner(
        key: TripHistoryWidgetKeys.detailsHoldReleasedBanner,
        tone: AppTone.success,
        title: l10n.kHoldReleased,
        message: l10n.kHoldReleasedMessage,
      );
    }
    return null;
  }

  List<Widget> _rows(AppLocalizations l10n) {
    final settled = trip.transactionStatus;
    final settledRow = settled == null
        ? null
        : _row(
            TripHistoryWidgetKeys.detailsPaymentStatusRow,
            l10n.kPaymentStatus,
            settled.label(l10n),
          );
    return switch (trip.status) {
      TripStatus.completed => [
        ?settledRow,
        if (trip.tipAmount case final amount? when amount > 0)
          _row(
            TripHistoryWidgetKeys.detailsTipRow,
            l10n.kDriverTip,
            CurrencyUtils.format(amount, currencyCode: trip.currencyCode),
            note: trip.tipStatus?.label(l10n),
          )
        else if (trip.tipStatus case final tip? when tip != TipStatus.pending)
          _row(
            TripHistoryWidgetKeys.detailsTipRow,
            l10n.kDriverTip,
            tip.label(l10n),
          ),
      ],
      TripStatus.cancelled => [
        if (trip.refundStatus case final refund?
            when refund != RefundStatus.noRefund)
          _row(
            TripHistoryWidgetKeys.detailsRefundRow,
            l10n.kRefund,
            refund.label(l10n, refundAmount: trip.refundedAmount),
            tone: refund.tone,
          ),
        // A fee-free cancellation only released the hold (nothing was
        // charged), so the banner says it all; no "refund amount" row.
        if (trip.refundedAmount case final amount?
            when amount > 0 && trip.refundStatus == RefundStatus.feeCharged)
          _row(
            TripHistoryWidgetKeys.detailsRefundAmountRow,
            l10n.kRefundAmount,
            CurrencyUtils.format(amount, currencyCode: trip.currencyCode),
            note: _percentNote(l10n, trip.refundedPercentage),
          ),
        if (trip.refundStatus == RefundStatus.feeCharged && settled != null)
          _row(
            TripHistoryWidgetKeys.detailsPaymentStatusRow,
            l10n.kPaymentStatus,
            settled.label(l10n),
            tone: settled.tone,
          ),
      ],
      _ => [
        if (trip.paymentStatus case final hold?)
          _row(
            TripHistoryWidgetKeys.detailsPaymentStatusRow,
            l10n.kPaymentStatus,
            hold.label(l10n),
          ),
      ],
    };
  }

  static Widget _row(
    Key key,
    String label,
    String value, {
    String? note,
    AppTone? tone,
  }) => AppDetailRow(
    key: key,
    label: label,
    value: value,
    note: note,
    valueTone: tone,
  );

  /// "25% of fare", or null without a share.
  static String? _percentNote(AppLocalizations l10n, num? percent) =>
      percent != null && percent > 0 ? l10n.kPercentOfFare(percent) : null;
}
