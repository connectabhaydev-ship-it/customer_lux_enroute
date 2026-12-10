import '../../../../../core/network/network.dart';
import '../../../domain/entities/rate_driver_params.dart';
import '../../models/rating_question_model.dart';
import '../../models/request/rate_driver_request_model.dart';

/// Ratings API (the rider's side).
abstract class RatingRemoteDataSource {
  Future<List<RatingQuestionModel>> getQuestions();
  Future<String> rateDriver(RateDriverParams params);
}

class RatingRemoteDataSourceImpl implements RatingRemoteDataSource {
  RatingRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/rating/questions` → `{ questionList[] }`. No response sample:
  /// the list is read from `data.questionList`, else `data` itself.
  @override
  Future<List<RatingQuestionModel>> getQuestions() async {
    final json = await _api.getApiService(url: ApiEndpoints.ratingQuestions);
    final map = json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final data = map['data'];
    final list = data is Map
        ? data['questionList']
        : data ?? map['questionList'];
    return RatingQuestionModel.listFromJson(list);
  }

  /// `POST /api/rating/user`. No response sample: only the readable message
  /// is read.
  @override
  Future<String> rateDriver(RateDriverParams params) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.rateDriver,
      body: RateDriverRequestModel(params).toJson(),
    );
    return ApiMessage.readable(json);
  }
}
