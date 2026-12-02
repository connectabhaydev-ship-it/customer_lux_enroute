import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// A saved card (`GET /api/card` → `cardList[]`). The full number and CVV
/// are never returned; only the masked number.
@immutable
class PaymentMethodEntity extends Equatable {
  const PaymentMethodEntity({
    required this.id,
    required this.maskedCard,
    this.scheme = CardScheme.other,
    this.holderName,
    this.expiryMonth,
    this.expiryYear,
    this.isDefault = false,
  });

  final String id;

  /// As sent by the API (e.g. `**** **** **** 4242`).
  final String maskedCard;
  final CardScheme scheme;
  final String? holderName;
  final int? expiryMonth;
  final int? expiryYear;
  final bool isDefault;

  /// The last four digits of [maskedCard] (fewer if it has fewer).
  String get last4 {
    final digits = maskedCard.replaceAll(_nonDigits, '');
    return digits.length <= _last4Length
        ? digits
        : digits.substring(digits.length - _last4Length);
  }

  static const int _last4Length = 4;
  static final _nonDigits = RegExp(r'\D');

  @override
  List<Object?> get props => [
    id,
    maskedCard,
    scheme,
    holderName,
    expiryMonth,
    expiryYear,
    isDefault,
  ];
}
