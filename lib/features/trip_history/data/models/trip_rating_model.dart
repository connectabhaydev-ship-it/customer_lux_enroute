import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../../rating/data/models/rating_question_model.dart';
import '../../domain/entities/trip_rating.dart';

/// JSON mapping for [TripRating] (`ratingByUser`, API and cache).
@immutable
class TripRatingModel extends TripRating {
  const TripRatingModel({
    required super.rating,
    super.id,
    super.remarks,
    super.questions,
    super.rater,
    super.rated,
    super.createdAt,
  });

  /// Null for a missing or empty map, or one without a `rating`.
  static TripRatingModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    final rating = JsonUtils.toNum(json?['rating']);
    if (json == null || rating == null) return null;
    return TripRatingModel(
      id: JsonUtils.toText(json['_id']),
      rating: rating,
      remarks: JsonUtils.toText(json['remarks']),
      questions: RatingQuestionModel.listFromJson(json['customQuestions']),
      rater: JsonUtils.toText(json['rater']),
      rated: JsonUtils.toText(json['rated']),
      createdAt: JsonUtils.fromEpochSeconds(json['insertDate']),
    );
  }

  factory TripRatingModel.fromEntity(TripRating r) => TripRatingModel(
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
