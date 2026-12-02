import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';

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

  /// Checks the email and mobile are free, then sends the `UR` code.
  @override
  Future<Either<Exception, String>> requestSignUpOtp(SignUpParams params) =>
      _guard(() async {
        await _remote.checkUserAvailability(params);
        return _remote.resendOtp(
          ResendOtpParams(mobile: params.phone, purpose: OtpPurpose.signUp),
        );
      });

  @override
  Future<Either<Exception, SessionEntity>> signUp(SignUpParams params) =>
      _guard(() async {
        final session = await _remote.register(params);
        await _authService.startSession(session);
        return session;
      });

  @override
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) =>
      _guard(() => _remote.verifyOtp(params));

  @override
  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) =>
      _guard(() => _remote.resendOtp(params));

  @override
  Future<Either<Exception, String>> forgotPassword(String mobile) =>
      _guard(() => _remote.forgotPassword(mobile));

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
