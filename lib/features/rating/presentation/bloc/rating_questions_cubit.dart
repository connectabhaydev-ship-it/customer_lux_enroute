import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/services/logger_service/logger_service.dart';
import '../../data/models/rating_question_model.dart';
import '../../domain/entities/rating_question.dart';
import '../../domain/use_cases/rating_use_case.dart';

/// The feedback questions on Rate Driver, cached so they're fetched once.
/// They're optional: a failure just leaves them out.
class RatingQuestionsCubit extends HydratedCubit<List<RatingQuestion>> {
  RatingQuestionsCubit({required RatingUseCase ratingUseCase})
    : _rating = ratingUseCase,
      super(const []);

  final RatingUseCase _rating;

  static const _tag = 'RatingQuestions';

  /// Fetches the questions unless they're cached.
  Future<void> load() async {
    if (state.isNotEmpty) return;
    final result = await _rating.getQuestions();
    if (isClosed) return;
    result.fold(
      (e) => AppLogger.warning('Questions failed', tag: _tag, error: e),
      emit,
    );
  }

  @override
  List<RatingQuestion>? fromJson(Map<String, dynamic> json) {
    try {
      return RatingQuestionModel.listFromJson(json['questions']);
    } on Object {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(List<RatingQuestion> state) => {
    'questions': [
      for (final q in state) RatingQuestionModel.fromEntity(q).toJson(),
    ],
  };
}
