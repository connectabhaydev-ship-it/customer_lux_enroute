import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// A feedback question the rider can pick on Rate Driver
/// (`GET /api/rating/questions`, `questionList[]`).
@immutable
class RatingQuestion extends Equatable {
  const RatingQuestion({required this.id, required this.text});

  /// `questionId`, sent back in `customQuestions`.
  final String id;
  final String text;

  @override
  List<Object?> get props => [id, text];
}
