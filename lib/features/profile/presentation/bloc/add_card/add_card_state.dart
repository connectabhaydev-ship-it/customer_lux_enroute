part of 'add_card_cubit.dart';

@immutable
class AddCardState extends Equatable {
  const AddCardState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.result,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The saved card and message, after a success.
  final AddCardResult? result;

  /// The server's readable message; empty when it sent only "Success".
  String? get successMessage => result?.message;

  @override
  List<Object?> get props => [apiStatus, errorMessage, result];
}
