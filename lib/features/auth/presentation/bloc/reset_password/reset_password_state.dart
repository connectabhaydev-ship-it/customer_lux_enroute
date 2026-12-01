part of 'reset_password_bloc.dart';

@immutable
class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  ResetPasswordState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => ResetPasswordState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage];
}
