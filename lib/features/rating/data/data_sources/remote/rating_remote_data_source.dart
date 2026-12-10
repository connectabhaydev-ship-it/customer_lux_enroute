import '../../../../../core/network/network.dart';
import '../../../../booking/data/models/booking_model.dart';
import '../../../domain/entities/rate_driver_params.dart';
import '../../models/rating_question_model.dart';
import '../../models/request/rate_driver_request_model.dart';

/// Ratings API (the rider's side).
abstract class RatingRemoteDataSource {
  Future<List<RatingQuestionModel>> getQuestions();
  Future<({BookingModel? booking, String message})> rateDriver(
    RateDriverParams params,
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

  /// `POST /api/rating/user` → `data`: the rated (or skipped) booking.
  @override
  Future<({BookingModel? booking, String message})> rateDriver(
    RateDriverParams params,
  ) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.rateDriver,
      body: RateDriverRequestModel(params).toJson(),
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    return (
      booking: data is Map<String, dynamic> && data.isNotEmpty
          ? BookingModel.fromJson(data)
          : null,
      message: ApiMessage.readable(json),
    );
  }
}
