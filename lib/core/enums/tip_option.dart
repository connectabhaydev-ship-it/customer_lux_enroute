import '../localization/l10n/app_localizations.dart';
import '../utils/currency_utils.dart';

/// A driver tip choice on Rate Driver: a preset amount (USD) or [other]
/// (the rider types it). UI text: [TipOptionX].
enum TipOption {
  five(5),
  ten(10),
  fifteen(15),
  other(null);

  const TipOption(this.amount);

  /// The preset amount; null for [other].
  final num? amount;
}

/// UI text for [TipOption].
extension TipOptionX on TipOption {
  /// "$5", "$10", "$15", "Other".
  String label(AppLocalizations l10n) => switch (amount) {
    final a? => CurrencyUtils.format(a),
    null => l10n.kOther,
  };
}
