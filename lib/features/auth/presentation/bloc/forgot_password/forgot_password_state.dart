part of 'forgot_password_bloc.dart';

@immutable
class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  ForgotPasswordState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => ForgotPasswordState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage];
}
