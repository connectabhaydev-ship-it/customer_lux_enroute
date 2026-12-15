import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../entities/change_password_param.dart';
import '../entities/login_param.dart';
import '../entities/resend_otp_param.dart';
import '../entities/reset_password_param.dart';
import '../entities/session_entity.dart';
import '../entities/sign_up_param.dart';
import '../entities/social_login_param.dart';
import '../entities/user_entity.dart';
import '../entities/verify_otp_param.dart';
import '../repositories/auth_repository.dart';

class AuthUseCase {
  AuthUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Exception, SessionEntity>> login(LoginParams params) =>
      _repository.login(params);

  bool isSocialAvailable(SocialProvider provider) =>
      _repository.isSocialAvailable(provider);

  Future<Either<Exception, SocialLoginParams?>> socialAccount(
    SocialProvider provider,
  ) => _repository.socialAccount(provider);

  Future<Either<Exception, SessionEntity?>> socialLogin(
    SocialLoginParams params,
  ) => _repository.socialLogin(params);

  Future<Either<Exception, String>> requestSignUpOtp(SignUpParams params) =>
      _repository.requestSignUpOtp(params);

  Future<Either<Exception, String>> requestContactChangeOtp(
    ResendOtpParams params,
  ) => _repository.requestContactChangeOtp(params);

  Future<Either<Exception, SessionEntity>> signUp(SignUpParams params) =>
      _repository.signUp(params);

  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) =>
      _repository.verifyOtp(params);

  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) =>
      _repository.resendOtp(params);

  Future<Either<Exception, String>> forgotPassword(String mobile) =>
      _repository.forgotPassword(mobile);

  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params) =>
      _repository.resetPassword(params);

  Future<Either<Exception, String>> changePassword(
    ChangePasswordParams params,
  ) => _repository.changePassword(params);

  Future<Either<Exception, String>> deleteAccount() =>
      _repository.deleteAccount();

  Future<Either<Exception, void>> logout() => _repository.logout();

  UserEntity? get currentUser => _repository.currentUser;
}
