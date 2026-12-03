import 'package:meta/meta.dart';

import '../../../../../core/services/services.dart';

/// `POST /api/card` body. Built from the provider's token and the safe card
/// details it reports; the card number and CVC are never included. A new
/// card is always sent as the default: adding one means the rider wants it.
@immutable
class AddCardRequestModel {
  const AddCardRequestModel({required this.token, required this.nameOnCard});

  final CardToken token;
  final String nameOnCard;

  /// Display mask in the API doc's shape (`**** **** **** 4242`).
  static const String _maskPrefix = '**** **** **** ';

  Map<String, dynamic> toJson() {
    final last4 = token.last4;
    final funding = token.funding;
    return {
      'cardToken': token.id,
      if (nameOnCard.trim().isNotEmpty) 'nameOnCard': nameOnCard.trim(),
      if (last4 != null) 'maskedCard': '$_maskPrefix$last4',
      'cardScheme': token.scheme.apiValue,
      if (funding != null) 'cardType': funding.apiValue,
      if (token.expiryMonth != null) 'expiryMonth': token.expiryMonth,
      if (token.expiryYear != null) 'expiryYear': token.expiryYear,
      'isDefault': true,
    };
  }
}
