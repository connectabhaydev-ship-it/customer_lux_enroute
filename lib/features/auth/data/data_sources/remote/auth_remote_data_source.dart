import '../../../../../core/network/network.dart';
import '../../../domain/entities/login_param.dart';
import '../../../domain/entities/resend_otp_param.dart';
import '../../../domain/entities/reset_password_param.dart';
import '../../../domain/entities/sign_up_param.dart';
import '../../../domain/entities/verify_otp_param.dart';
import '../../models/request/login_request_model.dart';
import '../../models/request/resend_otp_request_model.dart';
import '../../models/request/reset_password_request_model.dart';
import '../../models/request/sign_up_request_model.dart';
import '../../models/request/verify_otp_request_model.dart';
import '../../models/session_model.dart';

abstract class AuthRemoteDataSource {
  Future<SessionModel> login(LoginParams params);
  Future<String> signUp(SignUpParams params);
  Future<SessionModel> verifyEmail(VerifyOtpParams params);
  Future<String> verifyResetOtp(VerifyOtpParams params);
  Future<String> resendOtp(ResendOtpParams params);
  Future<String> forgotPassword(String email);
  Future<String> resetPassword(ResetPasswordParams params);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._api);

  final ApiService _api;

  Map<String, dynamic> _map(Object? json) =>
      json is Map<String, dynamic> ? json : const <String, dynamic>{};

  String _message(Object? json) => '${_map(json)['message'] ?? ''}';

  @override
  Future<SessionModel> login(LoginParams params) async => SessionModel.fromJson(
    _map(
      await _api.postApiService(
        url: ApiEndpoints.login,
        body: LoginRequestModel.fromEntity(params).toJson(),
      ),
    ),
  );

  @override
  Future<String> signUp(SignUpParams params) async => _message(
    await _api.postApiService(
      url: ApiEndpoints.register,
      body: SignUpRequestModel.fromEntity(params).toJson(),
    ),
  );

  @override
  Future<SessionModel> verifyEmail(VerifyOtpParams params) async =>
      SessionModel.fromJson(
        _map(
          await _api.postApiService(
            url: ApiEndpoints.verifyEmail,
            body: VerifyOtpRequestModel.fromEntity(params).toJson(),
          ),
        ),
      );

  @override
  Future<String> verifyResetOtp(VerifyOtpParams params) async {
    final json = _map(
      await _api.postApiService(
        url: ApiEndpoints.verifyResetOtp,
        body: VerifyOtpRequestModel.fromEntity(params).toJson(),
      ),
    );
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return '${data['resetToken'] ?? ''}';
  }

  @override
  Future<String> resendOtp(ResendOtpParams params) async => _message(
    await _api.postApiService(
      url: ApiEndpoints.resendOtp,
      body: ResendOtpRequestModel.fromEntity(params).toJson(),
    ),
  );

  @override
  Future<String> forgotPassword(String email) async => _message(
    await _api.postApiService(
      url: ApiEndpoints.forgotPassword,
      body: {'email': email.trim()},
    ),
  );

  @override
  Future<String> resetPassword(ResetPasswordParams params) async => _message(
    await _api.postApiService(
      url: ApiEndpoints.resetPassword,
      body: ResetPasswordRequestModel.fromEntity(params).toJson(),
    ),
  );

  @override
  Future<void> logout() => _api.postApiService(url: ApiEndpoints.logout);
}
