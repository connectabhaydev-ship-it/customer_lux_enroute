import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// A saved card (`GET /api/card` → `cardList[]`, `POST /api/card` → `data`). The full number and CVV
/// are never returned; only the masked number.
@immutable
class PaymentMethodEntity extends Equatable {
  const PaymentMethodEntity({
    required this.id,
    required this.maskedCard,
    this.scheme = CardScheme.other,
    this.funding,
    this.holderName,
    this.expiryMonth,
    this.expiryYear,
    this.isDefault = false,
    this.userId,
    this.stripeCustomerId,
    this.paymentMethodId,
    this.status,
    this.createdAt,
    this.insertedAt,
  });

  final String id;

  /// As sent by the API (e.g. `**** **** **** 4242`).
  final String maskedCard;
  final CardScheme scheme;

  /// `cardType`; null when it is neither credit nor debit.
  final CardFunding? funding;
  final String? holderName;
  final int? expiryMonth;
  final int? expiryYear;
  final bool isDefault;

  final String? userId;

  /// Stripe customer and payment-method ids (not secrets).
  final String? stripeCustomerId;
  final String? paymentMethodId;

  /// e.g. `active`; the API doc lists no values.
  final String? status;

  /// `creationDate` and `insertDate`.
  final DateTime? createdAt;
  final DateTime? insertedAt;

  /// The last four digits of [maskedCard] (fewer if it has fewer).
  String get last4 {
    final digits = maskedCard.replaceAll(_nonDigits, '');
    return digits.length <= _last4Length
        ? digits
        : digits.substring(digits.length - _last4Length);
  }

  /// The same card with [isDefault] changed (after another card becomes the
  /// default).
  PaymentMethodEntity copyWith({bool? isDefault}) => PaymentMethodEntity(
    id: id,
    maskedCard: maskedCard,
    scheme: scheme,
    funding: funding,
    holderName: holderName,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
    isDefault: isDefault ?? this.isDefault,
    userId: userId,
    stripeCustomerId: stripeCustomerId,
    paymentMethodId: paymentMethodId,
    status: status,
    createdAt: createdAt,
    insertedAt: insertedAt,
  );

  static const int _last4Length = 4;
  static final _nonDigits = RegExp(r'\D');

  @override
  List<Object?> get props => [
    id,
    maskedCard,
    scheme,
    funding,
    holderName,
    expiryMonth,
    expiryYear,
    isDefault,
    userId,
    stripeCustomerId,
    paymentMethodId,
    status,
    createdAt,
    insertedAt,
  ];
}

/// Card-list helpers shared by every screen that lists saved cards.
extension PaymentMethodListX on Iterable<PaymentMethodEntity> {
  /// The cards with the default card first; the rest keep their order.
  List<PaymentMethodEntity> get defaultFirst => [
    ...where((c) => c.isDefault),
    ...where((c) => !c.isDefault),
  ];

  /// The cards after [card] was added: it comes first and is the default
  /// (every card is created with `isDefault: true`).
  List<PaymentMethodEntity> withAdded(PaymentMethodEntity card) => [
    card.copyWith(isDefault: true),
    for (final c in this)
      if (c.id != card.id) c.copyWith(isDefault: false),
  ];

  /// The cards after the default flag of [id] was set to [isDefault],
  /// default first: setting it moves the flag to [id]; clearing it only
  /// unflags [id].
  List<PaymentMethodEntity> withDefault(String id, {required bool isDefault}) =>
      [
        for (final c in this)
          c.copyWith(
            isDefault: c.id == id ? isDefault : !isDefault && c.isDefault,
          ),
      ].defaultFirst;

  /// The cards after [id] was deleted.
  List<PaymentMethodEntity> without(String id) => [
    for (final c in this)
      if (c.id != id) c,
  ];
}
