part of 'sign_up_bloc.dart';

@immutable
class SignUpState extends Equatable {
  const SignUpState({this.apiStatus = ApiStatus.initial, this.errorMessage});

  final ApiStatus apiStatus;
  final String? errorMessage;

  SignUpState copyWith({
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => SignUpState(
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [apiStatus, errorMessage];
}
