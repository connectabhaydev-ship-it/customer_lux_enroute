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

abstract class AuthRepository {
  /// Signs in and starts the session.
  Future<Either<Exception, SessionEntity>> login(LoginParams params);

  /// Whether social login is launched and [provider] is set up for the
  /// running platform.
  bool isSocialAvailable(SocialProvider provider);

  /// Shows [provider]'s sign-in; null when the user cancels.
  Future<Either<Exception, SocialLoginParams?>> socialAccount(
    SocialProvider provider,
  );

  /// Social login; starts the session. Null = new rider: verify a mobile,
  /// then call again with [SocialLoginParams.withMobile].
  Future<Either<Exception, SessionEntity?>> socialLogin(
    SocialLoginParams params,
  );

  /// Sign-up step 1: fails if the email or mobile is taken, otherwise texts
  /// the sign-up code. Returns the server message.
  Future<Either<Exception, String>> requestSignUpOtp(SignUpParams params);

  /// Profile email / phone change: fails if the new value in [params] is
  /// already registered (same check as sign-up), otherwise sends the code
  /// to it. Returns the server message.
  Future<Either<Exception, String>> requestContactChangeOtp(
    ResendOtpParams params,
  );

  /// Sign-up last step: creates the account (with [SignUpParams.otpToken])
  /// and starts the session.
  Future<Either<Exception, SessionEntity>> signUp(SignUpParams params);

  /// Verifies a code; returns the single-use `otpToken`.
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params);

  Future<Either<Exception, String>> resendOtp(ResendOtpParams params);

  Future<Either<Exception, String>> forgotPassword(String mobile);

  Future<Either<Exception, String>> resetPassword(ResetPasswordParams params);

  /// Changes the signed-in user's password; returns the readable message.
  Future<Either<Exception, String>> changePassword(ChangePasswordParams params);

  /// Soft-deletes the signed-in rider, then clears the local session;
  /// returns the readable message.
  Future<Either<Exception, String>> deleteAccount();

  /// Tells the server (best effort), then clears the local session.
  Future<Either<Exception, void>> logout();

  /// The signed-in user from the current session, or null when signed out.
  UserEntity? get currentUser;

  /// Merges [user] into the stored session user (see
  /// [UserEntity.mergedWith]); returns the merged user, or null when signed
  /// out.
  Future<UserEntity?> updateCurrentUser(UserEntity user);
}
