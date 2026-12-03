part of 'payment_methods_cubit.dart';

@immutable
class PaymentMethodsState extends Equatable {
  const PaymentMethodsState({
    this.cards = const [],
    this.apiStatus = ApiStatus.initial,
    this.deletingId,
    this.defaultingId,
    this.errorMessage,
    this.successMessage,
    this.successAction,
  });

  final List<PaymentMethodEntity> cards;

  /// Status of loading the list.
  final ApiStatus apiStatus;

  /// The card being deleted, so its row can't be deleted twice.
  final String? deletingId;

  /// The card being made the default.
  final String? defaultingId;
  final String? errorMessage;

  /// The server's readable message after a delete or set-default; empty for
  /// a plain "Success".
  final String? successMessage;

  /// Which action [successMessage] belongs to (its fallback text).
  final PaymentCardAction? successAction;

  /// A card action is running, so no other one starts.
  bool get isBusy => deletingId != null || defaultingId != null;

  /// Nothing to show yet: the first load hasn't finished.
  bool get isFirstLoad =>
      cards.isEmpty && (apiStatus.isInitial || apiStatus.isLoading);

  /// Copies with new values; the busy ids and messages are cleared unless
  /// passed.
  PaymentMethodsState copyWith({
    List<PaymentMethodEntity>? cards,
    ApiStatus? apiStatus,
    String? deletingId,
    String? defaultingId,
    String? errorMessage,
    String? successMessage,
    PaymentCardAction? successAction,
  }) => PaymentMethodsState(
    cards: cards ?? this.cards,
    apiStatus: apiStatus ?? this.apiStatus,
    deletingId: deletingId,
    defaultingId: defaultingId,
    errorMessage: errorMessage,
    successMessage: successMessage,
    successAction: successAction,
  );

  @override
  List<Object?> get props => [
    cards,
    apiStatus,
    deletingId,
    defaultingId,
    errorMessage,
    successMessage,
    successAction,
  ];
}
