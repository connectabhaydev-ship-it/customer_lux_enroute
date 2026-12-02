/// Funding type of a card (`cardType` in the add-card API).
enum CardFunding {
  credit,
  debit;

  /// The API value (`credit`, `debit`).
  String get apiValue => name;

  /// Parses an API value or Stripe funding (`credit`, `debit`); null when
  /// it is neither (prepaid, unknown).
  static CardFunding? tryParse(String? value) =>
      values.asNameMap()[value?.toLowerCase()];
}
