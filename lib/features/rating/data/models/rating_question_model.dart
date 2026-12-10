import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/rating_question.dart';

/// JSON mapping for [RatingQuestion] (API and HydratedBloc cache). The API
/// doc names only `questionId`; the text key is read from the likely names
/// until a response sample exists.
@immutable
class RatingQuestionModel extends RatingQuestion {
  const RatingQuestionModel({required super.id, required super.text});

  /// Null without an id or text.
  static RatingQuestionModel? fromJson(Map<String, dynamic> json) {
    final id = JsonUtils.toText(json['questionId'] ?? json['_id']);
    final text = JsonUtils.toText(
      json['question'] ?? json['title'] ?? json['text'],
    );
    if (id == null || text == null) return null;
    return RatingQuestionModel(id: id, text: text);
  }

  static List<RatingQuestionModel> listFromJson(Object? json) => [
    for (final item in JsonUtils.toMapList(json)) ?fromJson(item),
  ];

  factory RatingQuestionModel.fromEntity(RatingQuestion e) =>
      RatingQuestionModel(id: e.id, text: e.text);

  Map<String, dynamic> toJson() => {'questionId': id, 'question': text};
}
