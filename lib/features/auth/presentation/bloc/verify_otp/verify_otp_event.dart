part of 'verify_otp_bloc.dart';

@immutable
sealed class VerifyOtpEvent extends Equatable {
  const VerifyOtpEvent();
}

@immutable
final class VerifyOtpSubmitted extends VerifyOtpEvent {
  const VerifyOtpSubmitted({
    required this.email,
    required this.otp,
    required this.purpose,
  });

  final String email;
  final String otp;
  final OtpPurpose purpose;

  @override
  List<Object?> get props => [email, otp, purpose];
}

@immutable
final class ResendOtpRequested extends VerifyOtpEvent {
  const ResendOtpRequested({required this.email, required this.purpose});

  final String email;
  final OtpPurpose purpose;

  @override
  List<Object?> get props => [email, purpose];
}
