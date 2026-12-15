import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/social_login_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'social_sign_in_state.dart';

// cache: off — auth flow with credentials, never persisted
class SocialSignInCubit extends Cubit<SocialSignInState> {
  SocialSignInCubit({required this._authUseCase})
    : super(const SocialSignInState());

  final AuthUseCase _authUseCase;

  /// Whether social login is launched and [provider] is set up for the
  /// running platform.
  bool isAvailable(SocialProvider provider) =>
      _authUseCase.isSocialAvailable(provider);

  /// Provider sign-in, then `social/login`. A signed-in rider is routed by
  /// the auth redirect; a new rider gets [SocialSignInState.newUser].
  Future<void> signIn(SocialProvider provider) async {
    if (state.apiStatus.isLoading) return;
    emit(SocialSignInState(apiStatus: ApiStatus.loading, provider: provider));
    final account = await _authUseCase.socialAccount(provider);
    final params = account.fold((e) {
      _fail(e);
      return null;
    }, (p) => p);
    if (params == null) {
      // Cancelled (or already failed above).
      if (state.apiStatus.isLoading) emit(const SocialSignInState());
      return;
    }
    final result = await _authUseCase.socialLogin(params);
    result.fold(
      _fail,
      (session) => emit(
        SocialSignInState(
          apiStatus: ApiStatus.success,
          provider: provider,
          newUser: session == null ? params : null,
        ),
      ),
    );
  }

  void _fail(Exception e) {
    if (e is RequestCancelledException) {
      emit(const SocialSignInState());
      return;
    }
    emit(
      SocialSignInState(apiStatus: ApiStatus.error, errorMessage: e.toString()),
    );
  }
}
