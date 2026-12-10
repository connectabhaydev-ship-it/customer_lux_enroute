import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// What the rider sends on Rate Driver: a rating (0–5) with optional
/// remarks, question ids and tip, or a skip ([skip]).
@immutable
class RateDriverParams extends Equatable {
  const RateDriverParams({
    required this.bookingId,
    required int this.rating,
    this.remarks,
    this.questionIds = const [],
    this.tip,
  });

  /// Skips the rating: no rating is required.
  const RateDriverParams.skip(this.bookingId)
    : rating = null,
      remarks = null,
      questionIds = const [],
      tip = null;

  final String bookingId;

  /// Stars 0–5; null when skipped.
  final int? rating;
  final String? remarks;

  /// Selected [RatingQuestion] ids.
  final List<String> questionIds;

  /// Tip in USD, charged to the booking's card.
  final num? tip;

  bool get isSkip => rating == null;

  @override
  List<Object?> get props => [bookingId, rating, remarks, questionIds, tip];
}
