import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'rating_question.dart';

/// A rating on a ride: the rider's of the driver (`ratingByUser`) or the
/// driver's of the rider (`ratingByDriver`). Its booking, user and driver ids
/// repeat the booking's, so they are not read.
@immutable
class RideRating extends Equatable {
  const RideRating({
    required this.rating,
    this.id,
    this.remarks,
    this.questions = const [],
    this.rater,
    this.rated,
    this.createdAt,
  });

  final String? id;

  /// Stars, 0–5.
  final num rating;
  final String? remarks;

  /// Every feedback question; the picked ones have `isSelected`.
  final List<RatingQuestion> questions;

  /// Who rated whom (`user` / `driver`).
  final String? rater;
  final String? rated;

  /// `insertDate` (epoch seconds).
  final DateTime? createdAt;

  /// The texts the rider picked ("Arrived on time").
  List<String> get highlights => [
    for (final q in questions)
      if (q.isSelected) q.text,
  ];

  @override
  List<Object?> get props => [
    id,
    rating,
    remarks,
    questions,
    rater,
    rated,
    createdAt,
  ];
}
