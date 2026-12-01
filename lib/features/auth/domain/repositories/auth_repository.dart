import 'package:dartz/dartz.dart';

import '../entities/login_param.dart';
import '../entities/resend_otp_param.dart';
import '../entities/reset_password_param.dart';
import '../entities/session_entity.dart';
import '../entities/sign_up_param.dart';
import '../entities/user_entity.dart';
import '../entities/verify_otp_param.dart';

abstract class AuthRepository {
  /// Signs in and starts the session.
  Future<Either<Exception, SessionEntity>> login(LoginParams params);

  /// Creates the account; a code is emailed. Returns the server message.
  Future<Either<Exception, String>> signUp(SignUpParams params);

  /// Verifies the sign-up code and starts the session.
  Future<Either<Exception, SessionEntity>> verifyEmail(VerifyOtpParams params);

  /// Verifies the reset code; returns the reset token.
  Future<Either<Exception, String>> verifyResetOtp(VerifyOtpParams params);

  Future<Either<Exception, String>> resendOtp(ResendOtpParams params);

  Future<Either<Exception, String>> forgotPassword(String email);

  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params);

  /// Tells the server (best effort), then clears the local session.
  Future<Either<Exception, void>> logout();

  /// The signed-in user from the current session, or null when signed out.
  UserEntity? get currentUser;
}
