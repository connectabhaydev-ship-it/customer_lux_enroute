part of 'rate_driver_cubit.dart';

@immutable
class RateDriverState extends Equatable {
  const RateDriverState({
    this.rating = AppConstants.ratingMaxStars,
    this.tip,
    this.questionIds = const [],
    this.skipped = false,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  /// Stars chosen (the design starts on all five).
  final int rating;

  /// The tip chip chosen; null for no tip.
  final TipOption? tip;

  /// Selected feedback question ids.
  final List<String> questionIds;

  /// The last send was Skip (not Submit).
  final bool skipped;
  final ApiStatus apiStatus;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  /// A copy for the form fields; the send status and messages reset.
  RateDriverState edit({
    int? rating,
    List<String>? questionIds,
    TipOption? Function()? tip,
  }) => RateDriverState(
    rating: rating ?? this.rating,
    tip: tip == null ? this.tip : tip(),
    questionIds: questionIds ?? this.questionIds,
  );

  /// A copy with a send status and its message.
  RateDriverState sending(
    ApiStatus apiStatus, {
    bool? skipped,
    String? errorMessage,
    String? successMessage,
  }) => RateDriverState(
    rating: rating,
    tip: tip,
    questionIds: questionIds,
    skipped: skipped ?? this.skipped,
    apiStatus: apiStatus,
    errorMessage: errorMessage,
    successMessage: successMessage,
  );

  @override
  List<Object?> get props => [
    rating,
    tip,
    questionIds,
    skipped,
    apiStatus,
    errorMessage,
    successMessage,
  ];
}
