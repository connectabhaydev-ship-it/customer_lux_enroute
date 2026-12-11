import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A feedback question the rider can pick on Rate Driver
/// (`GET /api/rating/questions`, `questionList[]`).
@immutable
class RatingQuestion extends Equatable {
  const RatingQuestion({
    required this.id,
    required this.text,
    this.type,
    this.sortOrder,
    this.insertedAt,
    this.isSelected = false,
  });

  /// `questionId`, sent back in `customQuestions`.
  final String id;

  /// `question`.
  final String text;

  /// Who the question is for (`user`: the rider rating a driver). The API
  /// doc lists no values, so it stays a string.
  final String? type;

  /// Position in the list (ascending).
  final int? sortOrder;

  /// `insertDate` (epoch seconds).
  final DateTime? insertedAt;

  /// Picked by the rater (only in a sent rating, `ratingByUser`).
  final bool isSelected;

  @override
  List<Object?> get props => [
    id,
    text,
    type,
    sortOrder,
    insertedAt,
    isSelected,
  ];
}
