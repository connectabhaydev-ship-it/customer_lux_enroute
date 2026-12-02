import 'package:dartz/dartz.dart';

import '../entities/add_card_param.dart';
import '../entities/payment_method_entity.dart';
import '../repositories/card_repository.dart';

class CardUseCase {
  CardUseCase(this._repository);

  final CardRepository _repository;

  Future<Either<Exception, List<PaymentMethodEntity>>> getCards() =>
      _repository.getCards();

  Future<Either<Exception, String>> addCard(AddCardParams params) =>
      _repository.addCard(params);

  Future<Either<Exception, String>> setDefaultCard(String cardId) =>
      _repository.setDefaultCard(cardId);

  Future<Either<Exception, String>> deleteCard(String cardId) =>
      _repository.deleteCard(cardId);
}
