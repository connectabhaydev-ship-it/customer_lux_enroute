import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/payment_method_entity.dart';

/// A card in `GET /api/card` → `data.cardList[]` and `POST /api/card` →
/// `data`. Stored with the API's keys in secure storage only.
@immutable
class CardModel extends PaymentMethodEntity {
  const CardModel({
    required super.id,
    required super.maskedCard,
    super.scheme,
    super.funding,
    super.holderName,
    super.expiryMonth,
    super.expiryYear,
    super.isDefault,
    super.userId,
    super.stripeCustomerId,
    super.paymentMethodId,
    super.status,
    super.createdAt,
    super.insertedAt,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
    id: '${json['cardId'] ?? ''}',
    maskedCard: '${json['maskedCard'] ?? ''}',
    scheme: CardScheme.fromName(json['cardScheme'] as String?),
    funding: CardFunding.tryParse(json['cardType'] as String?),
    holderName: json['nameOnCard'] as String?,
    expiryMonth: JsonUtils.toInt(json['expiryMonth']),
    expiryYear: JsonUtils.toInt(json['expiryYear']),
    isDefault: JsonUtils.toBool(json['isDefault']),
    userId: JsonUtils.toText(json['userId']),
    stripeCustomerId: JsonUtils.toText(json['stripeCustomerId']),
    paymentMethodId: JsonUtils.toText(json['paymentMethodId']),
    status: JsonUtils.toText(json['status']),
    createdAt: JsonUtils.toDate(json['creationDate']),
    insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
  );

  factory CardModel.fromEntity(PaymentMethodEntity card) => CardModel(
    id: card.id,
    maskedCard: card.maskedCard,
    scheme: card.scheme,
    funding: card.funding,
    holderName: card.holderName,
    expiryMonth: card.expiryMonth,
    expiryYear: card.expiryYear,
    isDefault: card.isDefault,
    userId: card.userId,
    stripeCustomerId: card.stripeCustomerId,
    paymentMethodId: card.paymentMethodId,
    status: card.status,
    createdAt: card.createdAt,
    insertedAt: card.insertedAt,
  );

  /// The stored form, read back by [CardModel.fromJson].
  Map<String, dynamic> toJson() => {
    'cardId': id,
    'maskedCard': maskedCard,
    'cardScheme': scheme.apiValue,
    'cardType': funding?.apiValue,
    'nameOnCard': holderName,
    'expiryMonth': expiryMonth,
    'expiryYear': expiryYear,
    'isDefault': isDefault,
    'userId': userId,
    'stripeCustomerId': stripeCustomerId,
    'paymentMethodId': paymentMethodId,
    'status': status,
    'creationDate': createdAt?.toUtc().toIso8601String(),
    'insertDate': JsonUtils.toEpochSecondsOrNull(insertedAt),
  };
}
