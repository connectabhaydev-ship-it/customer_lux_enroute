import '../../../../../core/design_system/tokens/app_motion.dart';
import '../../../domain/entities/login_param.dart';
import '../../../domain/entities/resend_otp_param.dart';
import '../../../domain/entities/reset_password_param.dart';
import '../../../domain/entities/sign_up_param.dart';
import '../../../domain/entities/verify_otp_param.dart';
import '../../models/session_model.dart';
import '../../models/user_model.dart';
import 'auth_remote_data_source.dart';

/// Offline stand-in for [AuthRemoteDataSourceImpl] while the API is muted
/// (`EnvironmentConfig.muteApi`): no network, every call succeeds after a
/// short wait so loaders still show. Any email, password or OTP is accepted.
/// Never used in production.
class AuthMockRemoteDataSource implements AuthRemoteDataSource {
  /// Fake values, not secrets.
  static const _accessToken = 'mock-access-token';
  static const _refreshToken = 'mock-refresh-token';
  static const _otpToken = 'mock-otp-token';
  static const _userId = 'mock-user';

  Future<void> _wait() => Future<void>.delayed(AppMotion.slower);

  SessionModel _session(String email, {String fullName = ''}) => SessionModel(
    accessToken: _accessToken,
    refreshToken: _refreshToken,
    user: UserModel(id: _userId, fullName: fullName, email: email.trim()),
  );

  @override
  Future<SessionModel> login(LoginParams params) async {
    await _wait();
    return _session(params.email);
  }

  @override
  Future<String> checkUserAvailability(SignUpParams params) async {
    await _wait();
    return '';
  }

  @override
  Future<SessionModel> register(SignUpParams params) async {
    await _wait();
    return _session(params.email, fullName: params.fullName);
  }

  @override
  Future<String> verifyOtp(VerifyOtpParams params) async {
    await _wait();
    return _otpToken;
  }

  @override
  Future<String> resendOtp(ResendOtpParams params) async {
    await _wait();
    return '';
  }

  @override
  Future<String> forgotPassword(String mobile) async {
    await _wait();
    return '';
  }

  @override
  Future<String> resetPassword(ResetPasswordParams params) async {
    await _wait();
    return '';
  }

  @override
  Future<void> logout() => _wait();
}
