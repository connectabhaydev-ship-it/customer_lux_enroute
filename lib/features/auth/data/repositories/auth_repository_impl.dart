import 'package:dartz/dartz.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';

import '../../domain/entities/change_password_param.dart';
import '../../domain/entities/login_param.dart';
import '../../domain/entities/resend_otp_param.dart';
import '../../domain/entities/reset_password_param.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/entities/sign_up_param.dart';
import '../../domain/entities/social_login_param.dart';
import '../../domain/entities/user_availability_param.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/verify_otp_param.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/remote/auth_remote_data_source.dart';
import '../services/auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this._remote,
    required this._authService,
    required this._socialAuth,
  });

  final AuthRemoteDataSource _remote;
  final AuthService _authService;
  final BaseSocialAuthService _socialAuth;

  @override
  bool isSocialAvailable(SocialProvider provider) =>
      AppConstants.socialLoginEnabled && _socialAuth.isConfigured(provider);

  @override
  Future<Either<Exception, SocialLoginParams?>> socialAccount(
    SocialProvider provider,
  ) => guardCall(() async {
    final account = await _socialAuth.signIn(provider);
    return account == null ? null : SocialLoginParams.fromAccount(account);
  });

  @override
  Future<Either<Exception, SessionEntity?>> socialLogin(
    SocialLoginParams params,
  ) => guardCall(() async {
    final response = await _remote.socialLogin(params);
    if (response == null) return null;
    final session = response.copyWith(
      user: response.user.signedInWith(params.provider),
    );
    await _authService.startSession(session);
    return session;
  });

  @override
  Future<Either<Exception, SessionEntity>> login(LoginParams params) =>
      guardCall(() async {
        final session = await _remote.login(params);
        await _authService.startSession(session);
        return session;
      });

  /// Checks the email and mobile are free, then sends the `UR` code.
  @override
  Future<Either<Exception, String>> requestSignUpOtp(SignUpParams params) =>
      guardCall(() async {
        await _remote.checkUserAvailability(
          UserAvailabilityParams(email: params.email, mobile: params.phone),
        );
        return _remote.resendOtp(
          ResendOtpParams(mobile: params.phone, purpose: OtpPurpose.signUp),
        );
      });

  /// Checks the new email / mobile is free, then sends the code to it.
  @override
  Future<Either<Exception, String>> requestContactChangeOtp(
    ResendOtpParams params,
  ) => guardCall(() async {
    await _remote.checkUserAvailability(
      UserAvailabilityParams(email: params.email, mobile: params.mobile),
    );
    return _remote.resendOtp(params);
  });

  @override
  Future<Either<Exception, SessionEntity>> signUp(SignUpParams params) =>
      guardCall(() async {
        final session = await _remote.register(params);
        await _authService.startSession(session);
        return session;
      });

  @override
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) =>
      guardCall(() => _remote.verifyOtp(params));

  @override
  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) =>
      guardCall(() => _remote.resendOtp(params));

  @override
  Future<Either<Exception, String>> forgotPassword(String mobile) =>
      guardCall(() => _remote.forgotPassword(mobile));

  @override
  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params) =>
      guardCall(() => _remote.resetPassword(params));

  @override
  Future<Either<Exception, String>> changePassword(
    ChangePasswordParams params,
  ) => guardCall(() => _remote.changePassword(params));

  /// The server soft-deletes the rider and ends the session, so the local
  /// session is cleared only once the call succeeds.
  @override
  Future<Either<Exception, String>> deleteAccount() => guardCall(() async {
    final message = await _remote.deleteAccount();
    await _authService.clearSession();
    return message;
  });

  /// Best effort on the server; always clears the local session.
  @override
  Future<Either<Exception, void>> logout() async {
    try {
      await _remote.logout();
    } on Exception {
      // Signing out locally must not depend on the network.
    }
    await _socialAuth.signOut();
    await _authService.clearSession();
    return const Right(null);
  }

  @override
  UserEntity? get currentUser => _authService.session?.user;

  @override
  Future<UserEntity?> updateCurrentUser(UserEntity user) =>
      _authService.updateUser(user);
}
