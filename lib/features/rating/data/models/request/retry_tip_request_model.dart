import 'package:meta/meta.dart';

import '../../../domain/entities/retry_tip_params.dart';

/// Body of `POST /api/rating/user/tip`; unset optional fields are left out.
@immutable
class RetryTipRequestModel {
  const RetryTipRequestModel(this.params);

  final RetryTipParams params;

  Map<String, dynamic> toJson() => {
    'bookingId': params.bookingId,
    'tipForDriver': ?params.tip,
    'cardId': ?params.cardId,
  };
}
