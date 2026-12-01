import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A saved card: bank name, last four digits and the bank / network logo.
@immutable
class PaymentMethodEntity extends Equatable {
  const PaymentMethodEntity({
    required this.id,
    required this.bankName,
    required this.last4,
    this.logoUrl,
    this.holderName,
    this.expiryMonth,
    this.expiryYear,
  });

  final String id;
  final String bankName;
  final String last4;

  /// Bank or card-network logo from the API.
  final String? logoUrl;

  /// Shown on the card details screen. The full number and CVV are never
  /// returned, so only [last4] is shown there.
  final String? holderName;
  final int? expiryMonth;
  final int? expiryYear;

  @override
  List<Object?> get props => [
    id,
    bankName,
    last4,
    logoUrl,
    holderName,
    expiryMonth,
    expiryYear,
  ];
}
