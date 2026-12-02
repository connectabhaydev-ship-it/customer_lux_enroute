import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/network/network.dart';
import '../../../../../core/services/services.dart';
import '../../../../auth/domain/entities/user_entity.dart';
import '../../../../auth/domain/use_cases/auth_use_case.dart';
import '../../../domain/entities/update_profile_param.dart';
import '../../../domain/use_cases/profile_use_case.dart';

part 'profile_state.dart';

/// The signed-in rider, read from the stored session (login + profile merged).
/// The profile API runs only on [load] (dashboard start, and only when no user
/// is stored) and [refresh] (pull to refresh); never when a screen opens.
/// [updateProfile] saves the edit form and [updatePhoto] the profile photo;
/// both store the result locally.
// cache: off — the user is already persisted in the secure session
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required this._profileUseCase, required this._authUseCase})
    : super(ProfileState(user: _authUseCase.currentUser));

  final ProfileUseCase _profileUseCase;
  final AuthUseCase _authUseCase;

  static const String _tag = 'Profile';

  /// Dashboard start (also after an app restart): fetches only when no user
  /// is stored yet. A failure only logs (no toast for background loads).
  Future<void> load() async {
    if (state.user?.id.isNotEmpty ?? false) return;
    await _fetch(reportErrors: false);
  }

  /// Hard refresh (pull to refresh): a failure keeps the user and alerts.
  Future<void> refresh() => _fetch(reportErrors: true);

  /// Re-reads the stored user (no API), e.g. after another screen saved it.
  void syncFromSession() {
    final user = _authUseCase.currentUser;
    if (user != null && user != state.user) emit(state.copyWith(user: user));
  }

  /// Saves the profile; success carries the server's readable message
  /// (`''` for a plain "Success"), failure the error message.
  Future<void> updateProfile(UpdateProfileParams params) async {
    if (state.apiStatus.isLoading) return;
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        clearError: true,
        clearSuccessMessage: true,
      ),
    );
    final result = await _profileUseCase.updateProfile(params);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        e is RequestCancelledException
            ? state.copyWith(apiStatus: ApiStatus.initial)
            : state.copyWith(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (saved) => emit(
        state.copyWith(
          user: saved.user,
          apiStatus: ApiStatus.success,
          successMessage: saved.message,
        ),
      ),
    );
  }

  /// Uploads the picked photo and saves its URL. Reports through
  /// [ProfileState.photoStatus] with the same message fields as
  /// [updateProfile].
  Future<void> updatePhoto(String filePath) async {
    if (state.photoStatus.isLoading) return;
    emit(
      state.copyWith(
        photoStatus: ApiStatus.loading,
        clearError: true,
        clearSuccessMessage: true,
      ),
    );
    final result = await _profileUseCase.updateProfilePhoto(filePath);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        e is RequestCancelledException
            ? state.copyWith(photoStatus: ApiStatus.initial)
            : state.copyWith(
                photoStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (saved) => emit(
        state.copyWith(
          user: saved.user,
          photoStatus: ApiStatus.success,
          successMessage: saved.message,
        ),
      ),
    );
  }

  Future<void> _fetch({required bool reportErrors}) async {
    emit(state.copyWith(apiStatus: ApiStatus.loading, clearError: true));
    final result = await _profileUseCase.getProfile();
    if (isClosed) return;
    result.fold(
      (e) {
        final cancelled = e is RequestCancelledException;
        if (!reportErrors || cancelled) {
          AppLogger.warning('Profile sync failed', tag: _tag, error: e);
          emit(state.copyWith(apiStatus: ApiStatus.initial));
          return;
        }
        emit(
          state.copyWith(
            apiStatus: ApiStatus.error,
            errorMessage: e.toString(),
          ),
        );
      },
      (user) => emit(state.copyWith(user: user, apiStatus: ApiStatus.success)),
    );
  }
}
