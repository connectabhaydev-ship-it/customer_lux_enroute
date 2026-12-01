part of 'forgot_password_bloc.dart';

@immutable
sealed class ForgotPasswordEvent extends Equatable {
  const ForgotPasswordEvent();
}

@immutable
final class ForgotPasswordSubmitted extends ForgotPasswordEvent {
  const ForgotPasswordSubmitted({required this.email});

  final String email;

  @override
  List<Object?> get props => [email];
}
