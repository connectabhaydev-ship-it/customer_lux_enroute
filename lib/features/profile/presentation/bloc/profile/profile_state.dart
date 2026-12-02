part of 'profile_cubit.dart';

@immutable
class ProfileState extends Equatable {
  const ProfileState({
    this.user,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
  });

  final UserEntity? user;
  final ApiStatus apiStatus;
  final String? errorMessage;

  ProfileState copyWith({
    UserEntity? user,
    ApiStatus? apiStatus,
    String? errorMessage,
    bool clearError = false,
  }) => ProfileState(
    user: user ?? this.user,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [user, apiStatus, errorMessage];
}
