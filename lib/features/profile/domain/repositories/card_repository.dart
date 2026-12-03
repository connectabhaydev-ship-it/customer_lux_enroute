import 'package:dartz/dartz.dart';

import '../entities/add_card_param.dart';
import '../entities/add_card_result.dart';
import '../entities/payment_method_entity.dart';

/// The rider's saved cards. Messages are the server's readable text, `''`
/// when it sent only "Success".
abstract class CardRepository {
  Future<Either<Exception, List<PaymentMethodEntity>>> getCards();

  /// Tokenizes the card with the payment provider, then saves the token.
  /// Returns the saved card, so the list is updated without a refetch.
  Future<Either<Exception, AddCardResult>> addCard(AddCardParams params);

  /// Sets ([isDefault] true) or clears (false) the card's default flag.
  Future<Either<Exception, String>> setDefaultCard(
    String cardId, {
    required bool isDefault,
  });

  /// Fails for the default card or one used by an active booking.
  Future<Either<Exception, String>> deleteCard(String cardId);
}
