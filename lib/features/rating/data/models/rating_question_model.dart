import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/rating_question.dart';

/// JSON mapping for [RatingQuestion] (API and HydratedBloc cache):
/// `{ type, question, sortOrder, insertDate, questionId }`.
@immutable
class RatingQuestionModel extends RatingQuestion {
  const RatingQuestionModel({
    required super.id,
    required super.text,
    super.type,
    super.sortOrder,
    super.insertedAt,
    super.isSelected,
  });

  /// Null without an id or text.
  static RatingQuestionModel? fromJson(Map<String, dynamic> json) {
    final id = JsonUtils.toText(json['questionId']);
    final text = JsonUtils.toText(json['question']);
    if (id == null || text == null) return null;
    return RatingQuestionModel(
      id: id,
      text: text,
      type: JsonUtils.toText(json['type']),
      sortOrder: JsonUtils.toInt(json['sortOrder']),
      insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
      isSelected: JsonUtils.toBool(json['isSelected']),
    );
  }

  /// The questions in `sortOrder` (those without one last, as sent).
  static List<RatingQuestionModel> listFromJson(Object? json) {
    final questions = [
      for (final item in JsonUtils.toMapList(json)) ?fromJson(item),
    ];
    return _bySortOrder(questions);
  }

  /// Stable: equal orders keep the server's order.
  static List<RatingQuestionModel> _bySortOrder(
    List<RatingQuestionModel> list,
  ) {
    final indexed = list.indexed.toList()
      ..sort((a, b) {
        final byOrder = (a.$2.sortOrder ?? _last).compareTo(
          b.$2.sortOrder ?? _last,
        );
        return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
      });
    return [for (final (_, q) in indexed) q];
  }

  static const int _last = 1 << 31;

  factory RatingQuestionModel.fromEntity(RatingQuestion e) =>
      RatingQuestionModel(
        id: e.id,
        text: e.text,
        type: e.type,
        sortOrder: e.sortOrder,
        insertedAt: e.insertedAt,
        isSelected: e.isSelected,
      );

  Map<String, dynamic> toJson() => {
    'questionId': id,
    'question': text,
    'type': type,
    'sortOrder': sortOrder,
    'insertDate': switch (insertedAt) {
      final at? => at.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond,
      null => null,
    },
    'isSelected': isSelected,
  };
}
