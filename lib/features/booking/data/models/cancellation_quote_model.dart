import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/cancellation_quote.dart';

/// `GET /api/booking/cancel?bookingId=` → `{ message, refundPercentage,
/// cancellationChargesPercentage, refundAmount, cancellationCharges }`.
@immutable
class CancellationQuoteModel extends CancellationQuote {
  const CancellationQuoteModel({
    required super.message,
    super.refundPercentage,
    super.cancellationChargesPercentage,
    super.refundAmount,
    super.cancellationCharges,
  });

  /// [fallbackMessage] is the envelope's readable message, used when the
  /// preview itself carries none.
  factory CancellationQuoteModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackMessage = '',
  }) {
    final message = '${json['message'] ?? ''}'.trim();
    return CancellationQuoteModel(
      message: message.isEmpty ? fallbackMessage : message,
      refundPercentage: JsonUtils.toNum(json['refundPercentage']),
      cancellationChargesPercentage: JsonUtils.toNum(
        json['cancellationChargesPercentage'],
      ),
      refundAmount: JsonUtils.toNum(json['refundAmount']),
      cancellationCharges: JsonUtils.toNum(json['cancellationCharges']),
    );
  }
}
