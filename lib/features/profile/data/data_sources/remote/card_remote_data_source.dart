import '../../../../../core/network/network.dart';
import '../../models/card_model.dart';
import '../../models/request/add_card_request_model.dart';

/// Cards API. Every call returns the server's readable message (`''` for a
/// plain "Success"), except [getCards].
abstract class CardRemoteDataSource {
  Future<List<CardModel>> getCards();
  Future<String> addCard(AddCardRequestModel request);
  Future<String> setDefaultCard(String cardId);
  Future<String> deleteCard(String cardId);
}

class CardRemoteDataSourceImpl implements CardRemoteDataSource {
  CardRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/card`: `data.cardList[]`, active cards, newest first.
  @override
  Future<List<CardModel>> getCards() async {
    final json = await _api.getApiService(url: ApiEndpoints.cards);
    final data = json is Map<String, dynamic> ? json['data'] : null;
    final list = data is Map<String, dynamic> ? data['cardList'] : null;
    if (list is! List) return const [];
    return [
      for (final item in list)
        if (item is Map<String, dynamic>) CardModel.fromJson(item),
    ];
  }

  /// `POST /api/card`. Stripe errors come back as `data.message`.
  @override
  Future<String> addCard(AddCardRequestModel request) async =>
      ApiMessage.readable(
        await _api.postApiService(
          url: ApiEndpoints.cards,
          body: request.toJson(),
        ),
      );

  /// `POST /api/card/default`.
  @override
  Future<String> setDefaultCard(String cardId) async => ApiMessage.readable(
    await _api.postApiService(
      url: ApiEndpoints.setDefaultCard,
      body: {'cardId': cardId},
    ),
  );

  /// `DELETE /api/card/{cardId}`.
  @override
  Future<String> deleteCard(String cardId) async => ApiMessage.readable(
    await _api.deleteApiService(url: ApiEndpoints.cardById(cardId)),
  );
}
