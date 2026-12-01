part of 'verify_otp_bloc.dart';

@immutable
class VerifyOtpState extends Equatable {
  const VerifyOtpState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.resetToken,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;
  final String? resetToken;

  VerifyOtpState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
    String? resetToken,
  }) => VerifyOtpState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    resetToken: resetToken ?? this.resetToken,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage, resetToken];
}
