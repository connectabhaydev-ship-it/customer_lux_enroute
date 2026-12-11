part of 'retry_tip_cubit.dart';

@immutable
class RetryTipState extends Equatable {
  const RetryTipState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  final ApiStatus apiStatus;

  /// Why it failed; null when cancelled, empty when the server gave no reason.
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  @override
  List<Object?> get props => [apiStatus, errorMessage, successMessage];
}
