import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// The card a booking is charged to and the payment's progress. Status
/// values are kept as sent: the API doc doesn't list them.
@immutable
class BookingPayment extends Equatable {
  const BookingPayment({
    this.cardId,
    this.maskedCard,
    this.cardScheme = CardScheme.other,
    this.nameOnCard,
    this.expiryMonth,
    this.expiryYear,
    this.paymentMethodId,
    this.servicePaymentId,
    this.stripeId,
    this.paymentStatus,
    this.transactionStatus,
    this.transactionStatusForTip,
  });

  final String? cardId;

  /// Last digits only here (`4242`), unlike a saved card.
  final String? maskedCard;
  final CardScheme cardScheme;
  final String? nameOnCard;
  final int? expiryMonth;

  /// Two digits here (`30`).
  final int? expiryYear;

  /// Stripe payment method and payment intent (`servicePaymentId`).
  final String? paymentMethodId;
  final String? servicePaymentId;
  final String? stripeId;

  /// e.g. `hold`.
  final String? paymentStatus;

  /// e.g. `pending`.
  final String? transactionStatus;
  final String? transactionStatusForTip;

  @override
  List<Object?> get props => [
    cardId,
    maskedCard,
    cardScheme,
    nameOnCard,
    expiryMonth,
    expiryYear,
    paymentMethodId,
    servicePaymentId,
    stripeId,
    paymentStatus,
    transactionStatus,
    transactionStatusForTip,
  ];
}
