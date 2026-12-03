import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../domain/entities/add_card_param.dart';
import '../../domain/entities/add_card_result.dart';
import '../../domain/entities/payment_method_entity.dart';
import '../../domain/repositories/card_repository.dart';
import '../data_sources/remote/card_remote_data_source.dart';
import '../models/request/add_card_request_model.dart';

class CardRepositoryImpl implements CardRepository {
  CardRepositoryImpl({
    required this._remote,
    required BaseCardTokenService cardTokenService,
  }) : _tokens = cardTokenService;

  final CardRemoteDataSource _remote;
  final BaseCardTokenService _tokens;

  @override
  Future<Either<Exception, List<PaymentMethodEntity>>> getCards() =>
      guardCall(_remote.getCards);

  @override
  Future<Either<Exception, AddCardResult>> addCard(AddCardParams params) =>
      guardCall(() async {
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
        return AddCardResult(card: saved.card, message: saved.message);
      });

  @override
  Future<Either<Exception, String>> setDefaultCard(
    String cardId, {
    required bool isDefault,
  }) => guardCall(() => _remote.setDefaultCard(cardId, isDefault: isDefault));

  @override
  Future<Either<Exception, String>> deleteCard(String cardId) =>
      guardCall(() => _remote.deleteCard(cardId));
}
