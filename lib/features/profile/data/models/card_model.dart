import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../domain/entities/payment_method_entity.dart';

/// A card in `GET /api/card` → `data.cardList[]`.
@immutable
class CardModel extends PaymentMethodEntity {
  const CardModel({
    required super.id,
    required super.maskedCard,
    super.scheme,
    super.holderName,
    super.expiryMonth,
    super.expiryYear,
    super.isDefault,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
    id: '${json['cardId'] ?? ''}',
    maskedCard: '${json['maskedCard'] ?? ''}',
    scheme: CardScheme.fromName(json['cardScheme'] as String?),
    holderName: json['nameOnCard'] as String?,
    expiryMonth: _int(json['expiryMonth']),
    expiryYear: _int(json['expiryYear']),
    isDefault: json['isDefault'] == true,
  );

  static int? _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}');
}
