import 'package:dartz/dartz.dart';

import '../entities/login_param.dart';
import '../entities/resend_otp_param.dart';
import '../entities/reset_password_param.dart';
import '../entities/session_entity.dart';
import '../entities/sign_up_param.dart';
import '../entities/user_entity.dart';
import '../entities/verify_otp_param.dart';
import '../repositories/auth_repository.dart';

class AuthUseCase {
  AuthUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Exception, SessionEntity>> login(LoginParams params) =>
      _repository.login(params);

  Future<Either<Exception, String>> signUp(SignUpParams params) =>
      _repository.signUp(params);

  Future<Either<Exception, SessionEntity>> verifyEmail(
    VerifyOtpParams params,
  ) => _repository.verifyEmail(params);

  Future<Either<Exception, String>> verifyResetOtp(VerifyOtpParams params) =>
      _repository.verifyResetOtp(params);

  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) =>
      _repository.resendOtp(params);

  Future<Either<Exception, String>> forgotPassword(String email) =>
      _repository.forgotPassword(email);

  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params) =>
      _repository.resetPassword(params);

  Future<Either<Exception, void>> logout() => _repository.logout();

  UserEntity? get currentUser => _repository.currentUser;
}
