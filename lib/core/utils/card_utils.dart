import 'package:credit_card_type_detector/credit_card_type_detector.dart';
import 'package:meta/meta.dart';

/// Card-network detection. The only file that imports
/// `credit_card_type_detector`, so the package can be swapped here.
@immutable
abstract final class CardUtils {
  const CardUtils._();

  static final _nonDigits = RegExp(r'\D');

  /// Best-matching network for a full or partial card [number] (separators
  /// ignored), or null when it's empty or matches none. The package returns
  /// every network for empty input, hence the explicit check.
  static CardNetwork? detect(String number) {
    final digits = number.replaceAll(_nonDigits, '');
    if (digits.isEmpty) return null;
    final types = detectCCType(digits);
    if (types.isEmpty) return null;
    final type = types.first;
    return CardNetwork(
      id: type.type,
      name: type.prettyType,
      lengths: List.unmodifiable(type.lengths),
      cvvLength: type.securityCode.length,
    );
  }
}

/// A card network (Visa, Mastercard, Amex …) and its number / CVV rules.
@immutable
class CardNetwork {
  const CardNetwork({
    required this.id,
    required this.name,
    required this.lengths,
    required this.cvvLength,
  });

  /// Stable id (`visa`, `mastercard`, `american_express` …), e.g. to pick a logo.
  final String id;
  final String name;

  /// Valid card-number lengths.
  final List<int> lengths;
  final int cvvLength;
}
