import 'package:dartz/dartz.dart';

import '../entities/add_card_param.dart';
import '../entities/payment_method_entity.dart';

/// The rider's saved cards. Messages are the server's readable text, `''`
/// when it sent only "Success".
abstract class CardRepository {
  Future<Either<Exception, List<PaymentMethodEntity>>> getCards();

  /// Tokenizes the card with the payment provider, then saves the token.
  Future<Either<Exception, String>> addCard(AddCardParams params);

  Future<Either<Exception, String>> setDefaultCard(String cardId);

  /// Fails for the default card or one used by an active booking.
  Future<Either<Exception, String>> deleteCard(String cardId);
}
