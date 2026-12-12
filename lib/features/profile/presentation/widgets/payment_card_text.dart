import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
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
}
