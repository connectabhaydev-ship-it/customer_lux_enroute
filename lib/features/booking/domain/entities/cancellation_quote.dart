import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// What cancelling a booking costs now (`GET /api/booking/cancel`). Shown as
/// the server sends it; the app never works the charges out itself.
@immutable
class CancellationQuote extends Equatable {
  const CancellationQuote({
    required this.message,
    this.refundAmount,
    this.cancellationCharges,
  });

  /// The server's explanation, shown to the rider.
  final String message;
  final num? refundAmount;
  final num? cancellationCharges;

  @override
  List<Object?> get props => [message, refundAmount, cancellationCharges];
}
