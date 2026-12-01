import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/payment_method_entity.dart';

// cache: off — payment details are sensitive and never stored on the device
class PaymentMethodsCubit extends Cubit<List<PaymentMethodEntity>> {
  PaymentMethodsCubit([super.initialState = const []]);

  // TODO(payment): load the saved cards from the payment-methods API once it's available.

  /// Removes the card locally.
  // TODO(payment): call the delete-card API first once it's available.
  void remove(String id) => emit([
    for (final card in state)
      if (card.id != id) card,
  ]);
}
