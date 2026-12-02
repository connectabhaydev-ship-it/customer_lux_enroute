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
  });

  final String mobile;
  final String otp;
  final OtpPurpose purpose;

  /// Registered after the code is verified ([OtpPurpose.signUp] only).
  final SignUpParams? signUp;

  @override
  List<Object?> get props => [mobile, otp, purpose, signUp?.email];
}

@immutable
final class ResendOtpRequested extends VerifyOtpEvent {
  const ResendOtpRequested({required this.mobile, required this.purpose});

  final String mobile;
  final OtpPurpose purpose;

  @override
  List<Object?> get props => [mobile, purpose];
}
