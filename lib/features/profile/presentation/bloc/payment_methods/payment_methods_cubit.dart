import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/entities/payment_method_entity.dart';
import '../../../domain/use_cases/card_use_case.dart';

part 'payment_methods_state.dart';

/// Profile → Payment: `GET /api/card`, `DELETE /api/card/{id}`.
// cache: off — payment details are sensitive and never stored on the device
class PaymentMethodsCubit extends Cubit<PaymentMethodsState> {
  PaymentMethodsCubit({required this._cardUseCase})
    : super(const PaymentMethodsState());

  final CardUseCase _cardUseCase;

  /// Loads the cards. With cards already shown this is a silent refresh:
  /// they stay until the new list arrives, and a failure only shows an alert.
  Future<void> load() async {
    if (state.apiStatus.isLoading) return;
    emit(state.copyWith(apiStatus: ApiStatus.loading));
    final result = await _cardUseCase.getCards();
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
      ),
      (cards) =>
          emit(state.copyWith(cards: cards, apiStatus: ApiStatus.success)),
    );
  }

  /// Deletes the card on the server, then removes it from the list.
  Future<void> remove(String id) async {
    if (state.deletingId != null) return;
    emit(state.copyWith(deletingId: id));
    final result = await _cardUseCase.deleteCard(id);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
      ),
      (message) => emit(
        state.copyWith(
          cards: [
            for (final card in state.cards)
              if (card.id != id) card,
          ],
          successMessage: message,
        ),
      ),
    );
  }
}
