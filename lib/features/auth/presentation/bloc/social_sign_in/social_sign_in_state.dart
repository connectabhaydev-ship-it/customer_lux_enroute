part of 'social_sign_in_cubit.dart';

@immutable
class SocialSignInState extends Equatable {
  const SocialSignInState({
    this.apiStatus = ApiStatus.initial,
    this.provider,
    this.errorMessage,
    this.newUser,
  });

  final ApiStatus apiStatus;

  /// The provider being signed in with (its button shows the spinner).
  final SocialProvider? provider;
  final String? errorMessage;

  /// Set on success when the API needs a verified mobile first.
  final SocialLoginParams? newUser;

  @override
  List<Object?> get props => [apiStatus, provider, errorMessage, newUser];
}
