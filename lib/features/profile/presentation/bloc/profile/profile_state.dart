part of 'profile_cubit.dart';

@immutable
class ProfileState extends Equatable {
  const ProfileState({
    this.user,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.photoStatus = ApiStatus.initial,
  });

  final UserEntity? user;
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The server's readable message after a profile update (`''` when it only
  /// said "Success").
  final String? successMessage;

  /// Profile photo upload + save, kept apart from [apiStatus] so a photo
  /// change never triggers the edit form's save handling.
  final ApiStatus photoStatus;

  ProfileState copyWith({
    UserEntity? user,
    ApiStatus? apiStatus,
    String? errorMessage,
    String? successMessage,
    ApiStatus? photoStatus,
    bool clearError = false,
    bool clearSuccessMessage = false,
  }) => ProfileState(
    user: user ?? this.user,
    apiStatus: apiStatus ?? this.apiStatus,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    successMessage: clearSuccessMessage
        ? null
        : successMessage ?? this.successMessage,
    photoStatus: photoStatus ?? this.photoStatus,
  );

  @override
  List<Object?> get props => [
    user,
    apiStatus,
    errorMessage,
    successMessage,
    photoStatus,
  ];
}
