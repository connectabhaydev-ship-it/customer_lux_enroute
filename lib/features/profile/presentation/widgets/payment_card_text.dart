import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../domain/entities/payment_method_entity.dart';

/// How a saved card reads in lists (Payment, Ride Summary).
extension PaymentCardTextX on PaymentMethodEntity {
  /// "Visa · Credit" (just the network when the funding is unknown).
  String title(AppLocalizations l10n) {
    final funding = this.funding;
    return funding == null
        ? scheme.label(l10n)
        : '${scheme.label(l10n)} ${AppStrings.dotSeparator} '
              '${funding.label(l10n)}';
  }

  /// "•••• 4242": only the last four digits, so the row never wraps.
  String get maskedLabel => '${AppStrings.maskedCardShortPrefix}$last4';

  /// "Exp 12/30", or null when the API sent no expiry.
  String? expiryLabel(AppLocalizations l10n) {
    final month = expiryMonth;
    final year = expiryYear;
    if (month == null || year == null) return null;
    return l10n.kCardExpiry(
      DateTimeUtils.format(DateTime(year, month), 'MM/yy'),
    );
  }

  /// A card row's subtitle: "•••• 4242 · Exp 12/30" (no expiry when unknown).
  String rowSubtitle(AppLocalizations l10n) => switch (expiryLabel(l10n)) {
    final expiry? => '$maskedLabel ${AppStrings.dotSeparator} $expiry',
    null => maskedLabel,
  };
}
