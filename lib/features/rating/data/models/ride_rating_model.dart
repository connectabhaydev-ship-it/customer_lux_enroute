import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/ride_rating.dart';
import 'rating_question_model.dart';

/// JSON mapping for [RideRating] (`ratingByUser` / `ratingByDriver`, API and
/// cache).
@immutable
class RideRatingModel extends RideRating {
  const RideRatingModel({
    required super.rating,
    super.id,
    super.remarks,
    super.questions,
    super.rater,
    super.rated,
    super.createdAt,
  });

  /// Null for a missing or empty map, or one without a `rating`.
  static RideRatingModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    final rating = JsonUtils.toNum(json?['rating']);
    if (json == null || rating == null) return null;
    return RideRatingModel(
      id: JsonUtils.toText(json['_id']),
      rating: rating,
      remarks: JsonUtils.toText(json['remarks']),
      questions: RatingQuestionModel.listFromJson(json['customQuestions']),
      rater: JsonUtils.toText(json['rater']),
      rated: JsonUtils.toText(json['rated']),
      createdAt: JsonUtils.fromEpochSeconds(json['insertDate']),
    );
  }

  factory RideRatingModel.fromEntity(RideRating r) => RideRatingModel(
    id: r.id,
    rating: r.rating,
    remarks: r.remarks,
    questions: r.questions,
    rater: r.rater,
    rated: r.rated,
    createdAt: r.createdAt,
  );

  /// Same shape as the API, so [fromJson] reads it back.
  Map<String, dynamic> toJson() => {
    '_id': id,
    'rating': rating,
    'remarks': remarks,
    'customQuestions': [
      for (final q in questions) RatingQuestionModel.fromEntity(q).toJson(),
    ],
    'rater': rater,
    'rated': rated,
    'insertDate': JsonUtils.toEpochSecondsOrNull(createdAt),
  };
}
