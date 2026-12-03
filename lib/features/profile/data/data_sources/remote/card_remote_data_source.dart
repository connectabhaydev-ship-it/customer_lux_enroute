import '../../../../../core/network/network.dart';
import '../../models/card_model.dart';
import '../../models/request/add_card_request_model.dart';

/// Cards API. Calls return the server's readable message (`''` for a plain
/// "Success"); [getCards] returns the list.
abstract class CardRemoteDataSource {
  Future<List<CardModel>> getCards();

  /// The saved card (null when `data` has none) and the message.
  Future<({CardModel? card, String message})> addCard(
    AddCardRequestModel request,
  );
  Future<String> setDefaultCard(String cardId, {required bool isDefault});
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

  /// `POST /api/card`: `data` is the saved card. Stripe errors come back as
  /// `data.message`.
  @override
  Future<({CardModel? card, String message})> addCard(
    AddCardRequestModel request,
  ) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.cards,
      body: request.toJson(),
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    final card = data is Map<String, dynamic> && data['cardId'] != null
        ? CardModel.fromJson(data)
        : null;
    return (card: card, message: ApiMessage.readable(json));
  }

  /// `POST /api/card/default`: sets or clears the card's default flag.
  @override
  Future<String> setDefaultCard(
    String cardId, {
    required bool isDefault,
  }) async => ApiMessage.readable(
    await _api.postApiService(
      url: ApiEndpoints.setDefaultCard,
      body: {'cardId': cardId, 'isDefault': isDefault},
    ),
  );

  /// `DELETE /api/card/{cardId}`.
  @override
  Future<String> deleteCard(String cardId) async => ApiMessage.readable(
    await _api.deleteApiService(url: ApiEndpoints.cardById(cardId)),
  );
}
