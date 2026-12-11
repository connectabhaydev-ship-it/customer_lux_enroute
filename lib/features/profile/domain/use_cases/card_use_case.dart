import 'package:dartz/dartz.dart';

import '../entities/add_card_param.dart';
import '../entities/add_card_result.dart';
import '../entities/payment_method_entity.dart';
import '../repositories/card_repository.dart';

class CardUseCase {
  CardUseCase(this._repository);

  final CardRepository _repository;

  List<PaymentMethodEntity>? get storedCards => _repository.storedCards;

  Future<void> warmUp() => _repository.warmUp();

  Future<Either<Exception, List<PaymentMethodEntity>>> getCards({
    bool refresh = false,
  }) => _repository.getCards(refresh: refresh);

  Future<Either<Exception, AddCardResult>> addCard(AddCardParams params) =>
      _repository.addCard(params);

  Future<Either<Exception, String>> setDefaultCard(
    String cardId, {
    bool isDefault = true,
  }) => _repository.setDefaultCard(cardId, isDefault: isDefault);

  Future<Either<Exception, String>> deleteCard(String cardId) =>
      _repository.deleteCard(cardId);
}
