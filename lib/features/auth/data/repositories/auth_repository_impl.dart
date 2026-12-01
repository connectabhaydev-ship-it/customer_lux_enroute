import 'package:dartz/dartz.dart';

import '../../domain/entities/login_param.dart';
import '../../domain/entities/resend_otp_param.dart';
import '../../domain/entities/reset_password_param.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/entities/sign_up_param.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/verify_otp_param.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/remote/auth_remote_data_source.dart';
import '../services/auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._remote, required this._authService});

  final AuthRemoteDataSource _remote;
  final AuthService _authService;

  Future<Either<Exception, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Exception catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Exception, SessionEntity>> login(LoginParams params) =>
      _guard(() async {
        final session = await _remote.login(params);
        await _authService.startSession(session);
        return session;
      });

  @override
  Future<Either<Exception, String>> signUp(SignUpParams params) =>
      _guard(() => _remote.signUp(params));

  @override
  Future<Either<Exception, SessionEntity>> verifyEmail(
    VerifyOtpParams params,
  ) => _guard(() async {
    final session = await _remote.verifyEmail(params);
    await _authService.startSession(session);
    return session;
  });

  @override
  Future<Either<Exception, String>> verifyResetOtp(VerifyOtpParams params) =>
      _guard(() => _remote.verifyResetOtp(params));

  @override
  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) =>
      _guard(() => _remote.resendOtp(params));

  @override
  Future<Either<Exception, String>> forgotPassword(String email) =>
      _guard(() => _remote.forgotPassword(email));

  @override
  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params) =>
      _guard(() => _remote.resetPassword(params));

  /// Best effort on the server; always clears the local session.
  @override
  Future<Either<Exception, void>> logout() async {
    try {
      await _remote.logout();
    } on Exception {
      // Signing out locally must not depend on the network.
    }
    await _authService.clearSession();
    return const Right(null);
  }

  @override
  UserEntity? get currentUser => _authService.session?.user;
}
