import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/payment_method_entity.dart';

/// A card in `GET /api/card` → `data.cardList[]` and `POST /api/card` →
/// `data`. Held in memory only (cards are never cached).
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
}
