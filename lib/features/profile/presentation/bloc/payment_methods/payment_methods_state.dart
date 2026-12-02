part of 'payment_methods_cubit.dart';

@immutable
class PaymentMethodsState extends Equatable {
  const PaymentMethodsState({
    this.cards = const [],
    this.apiStatus = ApiStatus.initial,
    this.deletingId,
    this.errorMessage,
    this.successMessage,
  });

  final List<PaymentMethodEntity> cards;

  /// Status of loading the list.
  final ApiStatus apiStatus;

  /// The card being deleted, so its row can't be deleted twice.
  final String? deletingId;
  final String? errorMessage;

  /// The server's readable message after a delete; empty for a plain
  /// "Success".
  final String? successMessage;

  /// Nothing to show yet: the first load hasn't finished.
  bool get isFirstLoad =>
      cards.isEmpty && (apiStatus.isInitial || apiStatus.isLoading);

  /// Copies with new values; the messages are cleared unless passed.
  PaymentMethodsState copyWith({
    List<PaymentMethodEntity>? cards,
    ApiStatus? apiStatus,
    String? deletingId,
    String? errorMessage,
    String? successMessage,
  }) => PaymentMethodsState(
    cards: cards ?? this.cards,
    apiStatus: apiStatus ?? this.apiStatus,
    deletingId: deletingId,
    errorMessage: errorMessage,
    successMessage: successMessage,
  );

  @override
  List<Object?> get props => [
    cards,
    apiStatus,
    deletingId,
    errorMessage,
    successMessage,
  ];
}
