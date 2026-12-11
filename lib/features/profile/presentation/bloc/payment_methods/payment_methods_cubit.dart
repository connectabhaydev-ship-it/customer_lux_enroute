import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/payment_method_entity.dart';
import '../../../domain/use_cases/card_use_case.dart';

part 'payment_methods_state.dart';

/// Profile → Payment: `GET /api/card`, `POST /api/card/default`,
/// `DELETE /api/card/{id}`.
// cache: off — CardRepository keeps the cards in secure storage, never in Hive
class PaymentMethodsCubit extends Cubit<PaymentMethodsState> {
  PaymentMethodsCubit({required this._cardUseCase})
    : super(const PaymentMethodsState());

  final CardUseCase _cardUseCase;

  /// Shows the stored cards, default first, at once (no skeleton); calls the
  /// API only when none are stored yet.
  Future<void> load() async {
    final stored = _cardUseCase.storedCards;
    if (stored == null) return _load(refresh: false);
    emit(
      state.copyWith(cards: stored.defaultFirst, apiStatus: ApiStatus.success),
    );
  }

  /// Pull to refresh: loads from the server. The cards shown stay until the
  /// new list arrives, and a failure only shows an alert.
  Future<void> refresh() => _load(refresh: true);

  Future<void> _load({required bool refresh}) async {
    if (state.apiStatus.isLoading) return;
    emit(state.copyWith(apiStatus: ApiStatus.loading));
    final result = await _cardUseCase.getCards(refresh: refresh);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        state.copyWith(
          apiStatus: ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
      ),
      (cards) => emit(
        state.copyWith(cards: cards.defaultFirst, apiStatus: ApiStatus.success),
      ),
    );
  }

  /// Adds a just-saved card from the add-card response at the top (the list
  /// is newest first, no refetch) as the default (it is created with
  /// `isDefault: true`); reloads when the response had no card.
  Future<void> added(PaymentMethodEntity? card) async {
    if (card == null) return load();
    emit(state.copyWith(cards: state.cards.withAdded(card)));
  }

  /// Sets ([isDefault] true) or clears (false) the card's default flag on
  /// the server, then updates the flags locally and moves the default card
  /// to the top (no refetch). [silent] skips
  /// the success toast. Returns whether it succeeded.
  Future<bool> setDefault(
    String id, {
    bool isDefault = true,
    bool silent = false,
  }) async {
    if (state.isBusy) return false;
    emit(state.copyWith(defaultingId: id));
    final result = await _cardUseCase.setDefaultCard(id, isDefault: isDefault);
    if (isClosed) return false;
    return result.fold(
      (e) {
        emit(
          state.copyWith(
            errorMessage: e is RequestCancelledException ? null : e.toString(),
          ),
        );
        return false;
      },
      (message) {
        emit(
          state.copyWith(
            cards: state.cards.withDefault(id, isDefault: isDefault),
            successMessage: silent ? null : message,
            successAction: silent ? null : PaymentCardAction.setDefault,
          ),
        );
        return true;
      },
    );
  }

  /// Deletes the card on the server, then removes it from the list (no
  /// refetch). The server refuses to delete the default card while other
  /// cards exist, so the first remaining one becomes the default first,
  /// silently. The only card is deleted directly (the server handles it).
  Future<void> remove(String id) async {
    if (state.isBusy) return;
    final isDefault = state.cards.any((c) => c.id == id && c.isDefault);
    final next = state.cards.where((c) => c.id != id).firstOrNull;
    if (isDefault && next != null) {
      if (!await setDefault(next.id, silent: true) || isClosed) return;
    }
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
          cards: state.cards.without(id),
          successMessage: message,
          successAction: PaymentCardAction.remove,
        ),
      ),
    );
  }
}
