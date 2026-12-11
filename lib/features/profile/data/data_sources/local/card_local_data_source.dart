import 'dart:convert';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/services/logger_service/logger_service.dart';
import '../../../../../core/services/storage_service/storage_service.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/payment_method_entity.dart';
import '../../models/card_model.dart';

/// The saved cards as the API returns them (masked number only; the full
/// number and CVC are never stored). Kept in **secure** storage, which is
/// cleared on logout, and tied to the account, so another user never sees
/// them.
abstract class CardLocalDataSource {
  /// The cards of [userId] already read or saved since launch, without
  /// waiting for storage; null when there are none in memory.
  List<PaymentMethodEntity>? cardsInMemory(String userId);

  /// The stored cards of [userId] (may be empty); null when none were
  /// stored, they belong to another account or they can't be read.
  Future<List<PaymentMethodEntity>?> readCards(String userId);

  /// Never throws: a failed write must not fail the API call before it.
  Future<void> saveCards(String userId, List<PaymentMethodEntity> cards);

  /// Forgets the list, so the next read loads it from the server. Never
  /// throws.
  Future<void> clearCards();
}

class CardLocalDataSourceImpl implements CardLocalDataSource {
  CardLocalDataSourceImpl(this._storage);

  final BaseStorageService _storage;

  /// Copy of the stored list, so screens show it on their first frame.
  ({String userId, List<PaymentMethodEntity> cards})? _memory;

  static const String _tag = 'CardLocal';
  static const String _userId = 'userId';
  static const String _cardList = 'cardList';

  @override
  List<PaymentMethodEntity>? cardsInMemory(String userId) =>
      _memory?.userId == userId ? _memory?.cards : null;

  @override
  Future<List<PaymentMethodEntity>?> readCards(String userId) async {
    final inMemory = cardsInMemory(userId);
    if (inMemory != null) return inMemory;
    try {
      final raw = await _storage.getSecureString(KeyConstants.paymentCards);
      if (raw == null || raw.isEmpty) return null;
      final json = JsonUtils.toMap(jsonDecode(raw));
      if (json == null || json[_userId] != userId) return null;
      if (json[_cardList] is! List) return null;
      final cards = List<PaymentMethodEntity>.unmodifiable([
        for (final card in JsonUtils.toMapList(json[_cardList]))
          CardModel.fromJson(card),
      ]);
      _memory = (userId: userId, cards: cards);
      return cards;
    } on Object catch (e) {
      _warn('unreadable', e);
      return null;
    }
  }

  @override
  Future<void> saveCards(String userId, List<PaymentMethodEntity> cards) async {
    _memory = (userId: userId, cards: List.unmodifiable(cards));
    try {
      await _storage.setSecureString(
        KeyConstants.paymentCards,
        jsonEncode({
          _userId: userId,
          _cardList: [
            for (final card in cards) CardModel.fromEntity(card).toJson(),
          ],
        }),
      );
    } on Object catch (e) {
      _warn('not stored', e);
    }
  }

  @override
  Future<void> clearCards() async {
    _memory = null;
    try {
      await _storage.removeSecure(KeyConstants.paymentCards);
    } on Object catch (e) {
      _warn('not cleared', e);
    }
  }

  /// Logs only the error's type: a format error quotes the stored JSON.
  static void _warn(String what, Object error) =>
      AppLogger.warning('Saved cards $what (${error.runtimeType})', tag: _tag);
}
