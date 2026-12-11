import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Charges a failed driver tip again. Without [tip] or [cardId] the server
/// uses the tip and card already on the booking.
@immutable
class RetryTipParams extends Equatable {
  const RetryTipParams({required this.bookingId, this.tip, this.cardId});

  final String bookingId;

  /// A new amount in USD.
  final num? tip;

  /// Another saved card.
  final String? cardId;

  @override
  List<Object?> get props => [bookingId, tip, cardId];
}
