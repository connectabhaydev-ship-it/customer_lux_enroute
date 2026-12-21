import '../../generated/assets.gen.dart';
import '../localization/l10n/app_localizations.dart';

/// Card network of a saved card (`cardScheme` in the cards API), covering
/// every card brand Stripe reports. UI text and logo: [CardSchemeX].
enum CardScheme {
  visa,
  mastercard,
  amex,
  discover,
  dinersClub,
  jcb,
  unionPay,
  cartesBancaires,
  eftposAu,
  interac,
  other;

  /// The value sent to the API and cached: Stripe's card brand id (`visa`,
  /// `mastercard`, `amex`, `discover`, `diners`, `jcb`, `unionpay`,
  /// `cartes_bancaires`, `eftpos_au`, `interac`, `other`). [fromName] reads
  /// it back.
  String get apiValue => switch (this) {
    dinersClub => 'diners',
    unionPay => 'unionpay',
    cartesBancaires => 'cartes_bancaires',
    eftposAu => 'eftpos_au',
    _ => name,
  };

  /// Parses an API value or a Stripe brand (`Visa`, `MasterCard`,
  /// `AmericanExpress`, `diners`, `UnionPay`, `cartes_bancaires`,
  /// `eftpos_au` …); anything unknown is [other].
  static CardScheme fromName(String? value) {
    final key = (value ?? '').toLowerCase().replaceAll(_nonLetters, '');
    return switch (key) {
      'visa' => visa,
      'mastercard' => mastercard,
      'amex' || 'americanexpress' => amex,
      'discover' => discover,
      'diners' || 'dinersclub' => dinersClub,
      'jcb' => jcb,
      'unionpay' => unionPay,
      'cartesbancaires' => cartesBancaires,
      'eftpos' || 'eftposau' => eftposAu,
      'interac' => interac,
      _ => other,
    };
  }

  static final _nonLetters = RegExp('[^a-z]');
}

/// UI text and logo for [CardScheme].
extension CardSchemeX on CardScheme {

  /// "Visa", "Mastercard", "American Express" … "Card" for [CardScheme.other].
  String label(AppLocalizations l10n) => switch (this) {
    CardScheme.visa => l10n.kCardSchemeVisa,
    CardScheme.mastercard => l10n.kCardSchemeMastercard,
    CardScheme.amex => l10n.kCardSchemeAmex,
    CardScheme.discover => l10n.kCardSchemeDiscover,
    CardScheme.dinersClub => l10n.kCardSchemeDinersClub,
    CardScheme.jcb => l10n.kCardSchemeJcb,
    CardScheme.unionPay => l10n.kCardSchemeUnionPay,
    CardScheme.cartesBancaires => l10n.kCardSchemeCartesBancaires,
    CardScheme.eftposAu => l10n.kCardSchemeEftposAu,
    CardScheme.interac => l10n.kCardSchemeInterac,
    CardScheme.other => l10n.kCardSchemeOther,
  };

  /// Network logo from `assets/svgs/cards/`; a generic card for
  /// [CardScheme.other].
  String get logoPath => switch (this) {
    CardScheme.visa => Assets.svgs.cards.visa.path,
    CardScheme.mastercard => Assets.svgs.cards.mastercard.path,
    CardScheme.amex => Assets.svgs.cards.amex.path,
    CardScheme.discover => Assets.svgs.cards.discover.path,
    CardScheme.dinersClub => Assets.svgs.cards.dinersClub.path,
    CardScheme.jcb => Assets.svgs.cards.jcb.path,
    CardScheme.unionPay => Assets.svgs.cards.unionpay.path,
    CardScheme.cartesBancaires => Assets.svgs.cards.cartesBancaires.path,
    CardScheme.eftposAu => Assets.svgs.cards.eftposAu.path,
    CardScheme.interac => Assets.svgs.cards.interac.path,
    CardScheme.other => Assets.svgs.cards.generic.path,
  };
}
