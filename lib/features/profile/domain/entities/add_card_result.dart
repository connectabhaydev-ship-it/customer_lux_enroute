import 'package:meta/meta.dart';

import 'payment_method_entity.dart';

/// The saved card from `POST /api/card` (null when the response had none, so
/// the list reloads instead) and the server's readable message (`''` when it
/// only says "Success").
@immutable
class AddCardResult {
  const AddCardResult({required this.card, required this.message});

  final PaymentMethodEntity? card;
  final String message;
}
