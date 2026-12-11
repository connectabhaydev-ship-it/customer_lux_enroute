part of 'social_phone_cubit.dart';

@immutable
class SocialPhoneState extends Equatable {
  const SocialPhoneState({
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.message,
  });

  final ApiStatus apiStatus;
  final String? errorMessage;

  /// Server message after the code is sent (success toast).
  final String? message;

  @override
  List<Object?> get props => [apiStatus, errorMessage, message];
}
