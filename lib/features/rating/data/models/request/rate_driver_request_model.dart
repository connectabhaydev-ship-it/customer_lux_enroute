import 'package:meta/meta.dart';

import '../../../domain/entities/rate_driver_params.dart';

/// Body of `POST /api/rating/user`: the rating, or
/// `isRatingSkippedByUser: true` for Skip. Empty optional fields are left
/// out.
@immutable
class RateDriverRequestModel {
  const RateDriverRequestModel(this.params);

  final RateDriverParams params;

  Map<String, dynamic> toJson() {
    final p = params;
    final remarks = p.remarks?.trim() ?? '';
    final tip = p.tip;
    return {
      'bookingId': p.bookingId,
      if (p.rating case final rating?) ...{
        'rating': rating,
        if (remarks.isNotEmpty) 'remarks': remarks,
        if (p.questionIds.isNotEmpty) 'customQuestions': p.questionIds,
        if (tip != null && tip > 0) 'tipForDriver': tip,
      } else
        'isRatingSkippedByUser': true,
    };
  }
}
