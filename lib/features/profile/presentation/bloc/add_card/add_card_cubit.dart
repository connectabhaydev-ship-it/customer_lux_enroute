import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/entities/add_card_param.dart';
import '../../../domain/entities/add_card_result.dart';
import '../../../domain/use_cases/card_use_case.dart';

part 'add_card_state.dart';

/// Add Card: tokenizes the card, then `POST /api/card`.
// cache: off — card details are sensitive and never stored on the device
class AddCardCubit extends Cubit<AddCardState> {
  AddCardCubit({required this._cardUseCase}) : super(const AddCardState());

  final CardUseCase _cardUseCase;

  Future<void> addCard(AddCardParams params) async {
    if (state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(const AddCardState(apiStatus: ApiStatus.loading));
    final result = await _cardUseCase.addCard(params);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        e is RequestCancelledException
            ? const AddCardState()
            : AddCardState(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (result) =>
          emit(AddCardState(apiStatus: ApiStatus.success, result: result)),
    );
  }
}
