import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../domain/entities/add_card_param.dart';
import '../../domain/entities/add_card_result.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../data_sources/local/card_local_data_source.dart';
import '../data_sources/remote/card_remote_data_source.dart';
import '../models/request/add_card_request_model.dart';

class CardRepositoryImpl implements CardRepository {
  CardRepositoryImpl({
    required this._remote,
    required this._local,
    required BaseAuthService authService,
    required BaseCardTokenService cardTokenService,
  }) : _auth = authService,
       _tokens = cardTokenService {
    // Lives as long as the app: forgets the cards in memory on logout.
    _auth.authState.addListener(_onAuthChanged);
  }

  final CardRemoteDataSource _remote;
  final CardLocalDataSource _local;
  final BaseAuthService _auth;
  final BaseCardTokenService _tokens;

  void _onAuthChanged() {
    if (!_auth.authState.value) unawaited(_local.clearCards());
  }

  @override
  List<PaymentMethodEntity>? get storedCards {
    final userId = _auth.userId;
    return userId == null ? null : _local.cardsInMemory(userId);
  }

  @override
  Future<void> warmUp() async {
    final userId = _auth.userId;
    if (userId != null) await _local.readCards(userId);
  }

  @override
  Future<Either<Exception, List<PaymentMethodEntity>>> getCards({
    bool refresh = false,
  }) => guardCall(() async {
    final userId = _auth.userId;
    if (!refresh && userId != null) {
      final stored = await _local.readCards(userId);
      if (stored != null) return stored;
    }
    final cards = await _remote.getCards();
    if (_isSignedIn(userId)) await _local.saveCards(userId!, cards);
    return cards;
  });

  @override
  Future<Either<Exception, AddCardResult>> addCard(AddCardParams params) =>
      guardCall(() async {
        final userId = _auth.userId;
        final token = await _tokens.createCardToken(
          CardTokenRequest(
            number: params.number,
            cvc: params.cvc,
            expiryMonth: params.expiryMonth,
            expiryYear: params.expiryYear,
            holderName: params.holderName,
          ),
        );
        final saved = await _remote.addCard(
          AddCardRequestModel(token: token, nameOnCard: params.holderName),
        );
        final card = saved.card;
        if (card == null) {
          // Unknown new card: the next read loads the list again.
          await _local.clearCards();
        } else {
          await _updateStored(userId, (cards) => cards.withAdded(card));
        }
        return AddCardResult(card: saved.card, message: saved.message);
      });

  @override
  Future<Either<Exception, String>> setDefaultCard(
    String cardId, {
    required bool isDefault,
  }) => guardCall(() async {
    final userId = _auth.userId;
    final message = await _remote.setDefaultCard(cardId, isDefault: isDefault);
    await _updateStored(
      userId,
      (cards) => cards.withDefault(cardId, isDefault: isDefault),
    );
    return message;
  });

  @override
  Future<Either<Exception, String>> deleteCard(String cardId) =>
      guardCall(() async {
        final userId = _auth.userId;
        final message = await _remote.deleteCard(cardId);
        await _updateStored(userId, (cards) => cards.without(cardId));
        return message;
      });

  /// Applies a change the server accepted to the stored list. With nothing
  /// stored there is nothing to update: the next read loads the full list.
  Future<void> _updateStored(
    String? userId,
    List<PaymentMethodEntity> Function(List<PaymentMethodEntity> cards) change,
  ) async {
    if (!_isSignedIn(userId)) return;
    final stored = await _local.readCards(userId!);
    if (stored != null) await _local.saveCards(userId, change(stored));
  }

  /// [userId] (read before the call) is still signed in, so a response that
  /// arrives after logout is never stored.
  bool _isSignedIn(String? userId) => userId != null && userId == _auth.userId;
}
