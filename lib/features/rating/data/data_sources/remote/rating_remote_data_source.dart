import '../../../../../core/network/network.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../../booking/data/models/booking_rating_model.dart';
import '../../../domain/entities/rate_driver_params.dart';
import '../../../domain/entities/retry_tip_params.dart';
import '../../models/rating_question_model.dart';
import '../../models/request/rate_driver_request_model.dart';
import '../../models/request/retry_tip_request_model.dart';

/// Ratings API (the rider's side).
abstract class RatingRemoteDataSource {
  Future<List<RatingQuestionModel>> getQuestions();
  Future<({BookingRatingModel? rating, String message})> rateDriver(
    RateDriverParams params,
  );
  Future<({BookingRatingModel? rating, String message})> retryTip(
    RetryTipParams params,
  );
}

class RatingRemoteDataSourceImpl implements RatingRemoteDataSource {
  RatingRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/rating/questions` → `data.questionList[]`.
  @override
  Future<List<RatingQuestionModel>> getQuestions() async {
    final json = await _api.getApiService(url: ApiEndpoints.ratingQuestions);
    final data = json is Map<String, dynamic> ? json['data'] : null;
    return RatingQuestionModel.listFromJson(
      data is Map ? data['questionList'] : null,
    );
  }

  /// `POST /api/rating/user` → `data`: what the rating (or skip) changed.
  @override
  Future<({BookingRatingModel? rating, String message})> rateDriver(
    RateDriverParams params,
  ) async => _result(
    await _api.postApiService(
      url: ApiEndpoints.rateDriver,
      body: RateDriverRequestModel(params).toJson(),
    ),
  );

  /// `POST /api/rating/user/tip` → same `data`. A declined charge is a 400
  /// with that object too, so it is returned, not thrown; a 400 with only
  /// text (validation) is thrown.
  @override
  Future<({BookingRatingModel? rating, String message})> retryTip(
    RetryTipParams params,
  ) async {
    try {
      return _result(
        await _api.postApiService(
          url: ApiEndpoints.retryTip,
          body: RetryTipRequestModel(params).toJson(),
        ),
      );
    } on BadRequestException catch (e) {
      final rating = BookingRatingModel.fromJson(e.data);
      if (rating == null) rethrow;
      return (rating: rating, message: e.message);
    }
  }

  /// The text is in `data.message`, else in the envelope.
  static ({BookingRatingModel? rating, String message}) _result(Object? json) {
    final data = json is Map<String, dynamic>
        ? JsonUtils.toMap(json['data'])
        : null;
    return (
      rating: BookingRatingModel.fromJson(data),
      message: ApiMessage.readable(
        JsonUtils.toText(data?['message']) == null ? json : data,
      ),
    );
  }
}
