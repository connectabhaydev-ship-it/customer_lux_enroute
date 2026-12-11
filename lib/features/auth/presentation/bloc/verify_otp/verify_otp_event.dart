part of 'verify_otp_bloc.dart';

@immutable
sealed class VerifyOtpEvent extends Equatable {
  const VerifyOtpEvent();
}

@immutable
final class VerifyOtpSubmitted extends VerifyOtpEvent {
  const VerifyOtpSubmitted({
    required this.mobile,
    required this.otp,
    required this.purpose,
    this.signUp,
    this.socialLogin,
  });

  final String mobile;
  final String otp;
  final OtpPurpose purpose;

  /// Registered after the code is verified ([OtpPurpose.signUp] only).
  final SignUpParams? signUp;

  /// Logged in with the verified mobile ([OtpPurpose.signUp] only).
  final SocialLoginParams? socialLogin;

  @override
  List<Object?> get props => [
    mobile,
    otp,
    purpose,
    signUp?.email,
    socialLogin?.providerId,
  ];
}

@immutable
final class ResendOtpRequested extends VerifyOtpEvent {
  const ResendOtpRequested({required this.mobile, required this.purpose});

  final String mobile;
  final OtpPurpose purpose;

  @override
  List<Object?> get props => [mobile, purpose];
}
