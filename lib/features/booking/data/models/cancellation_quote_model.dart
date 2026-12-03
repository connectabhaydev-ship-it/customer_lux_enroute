import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/cancellation_quote.dart';

/// `GET /api/booking/cancel?bookingId=` → `data`: `{ message, refundAmount,
/// cancellationCharges, … }`.
@immutable
class CancellationQuoteModel extends CancellationQuote {
  const CancellationQuoteModel({
    required super.message,
    super.refundAmount,
    super.cancellationCharges,
  });

  factory CancellationQuoteModel.fromJson(Map<String, dynamic> json) =>
      CancellationQuoteModel(
        message: '${json['message'] ?? ''}',
        refundAmount: JsonUtils.toNum(json['refundAmount']),
        cancellationCharges: JsonUtils.toNum(json['cancellationCharges']),
      );
}
