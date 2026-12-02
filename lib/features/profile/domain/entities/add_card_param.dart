import 'package:meta/meta.dart';

/// A card typed on Add Card. The number and CVC are only tokenized by the
/// payment provider; our API receives the token, never these values.
@immutable
class AddCardParams {
  const AddCardParams({
    required this.number,
    required this.cvc,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
  });

  /// Digits only.
  final String number;
  final String cvc;
  final int expiryMonth;
  final int expiryYear;
  final String holderName;

  /// Keeps the card number and CVC out of logs.
  @override
  String toString() => 'AddCardParams(****)';
}
