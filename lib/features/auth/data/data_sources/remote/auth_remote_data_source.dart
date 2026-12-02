import '../../../../../core/enums/enums.dart';
import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/services/services.dart';
import '../../../domain/entities/login_param.dart';
import '../../../domain/entities/resend_otp_param.dart';
import '../../../domain/entities/reset_password_param.dart';
import '../../../domain/entities/sign_up_param.dart';
import '../../../domain/entities/verify_otp_param.dart';
import '../../models/request/login_request_model.dart';
import '../../models/request/resend_otp_request_model.dart';
import '../../models/request/reset_password_request_model.dart';
import '../../models/request/sign_up_request_model.dart';
import '../../models/request/user_availability_request_model.dart';
import '../../models/request/verify_otp_request_model.dart';
import '../../models/session_model.dart';
import '../../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<SessionModel> login(LoginParams params);
  Future<String> checkUserAvailability(SignUpParams params);
  Future<SessionModel> register(SignUpParams params);
  Future<String> verifyOtp(VerifyOtpParams params);
  Future<String> resendOtp(ResendOtpParams params);
  Future<String> forgotPassword(String mobile);
  Future<String> resetPassword(ResetPasswordParams params);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._api, this._appInfo);

  final ApiService _api;
  final BaseAppInfoService _appInfo;

  Map<String, dynamic> _map(Object? json) =>
      json is Map<String, dynamic> ? json : const <String, dynamic>{};

  /// The readable message: `data` when it is a string (e.g. "Verification
  /// code generated successfully"), otherwise the envelope's `message`.
  String _message(Object? json) {
    final map = _map(json);
    final data = map['data'];
    if (data is String && data.trim().isNotEmpty) return data;
    return '${map['message'] ?? ''}';
  }

  /// Like [_message], but `''` when the server only says "Success", so the
  /// UI shows its own text instead.
  String _readableMessage(Object? json) {
    final message = _message(json);
    return message.toLowerCase() ==
            NetworkConstants.genericSuccessMessage.toLowerCase()
        ? ''
        : message;
  }

  /// The body's `data` is the user; the token comes back in the
  /// `Authorization` response header (raw JWT). There is no refresh token.
  @override
  Future<SessionModel> login(LoginParams params) async => _session(
    await _api.postWithHeadersApiService(
      url: ApiEndpoints.login,
      body: LoginRequestModel.fromEntity(
        params,
        version: _appInfo.version,
      ).toJson(),
    ),
  );

  /// The session from a login-shaped response (login, register): `data` is
  /// the user, the token is the `Authorization` header. No token is an error.
  SessionModel _session(ApiRawResponse response) {
    final token = response.header(NetworkConstants.authorizationHeader);
    if (token == null || token.isEmpty) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    return SessionModel(
      accessToken: token,
      refreshToken: '',
      user: UserModel.fromJson(_map(_map(response.data)['data'])),
    );
  }

  /// Sign-up step 1. Success: "Continue for OTP."; a taken email or mobile
  /// is a 400 whose `data` is the reason (surfaced by the error parser).
  @override
  Future<String> checkUserAvailability(SignUpParams params) async =>
      _readableMessage(
        await _api.postApiService(
          url: ApiEndpoints.checkUserAvailability,
          body: UserAvailabilityRequestModel.fromEntity(params).toJson(),
        ),
      );

  /// Sign-up last step, with the `otpToken` from verifying the `UR` code.
  /// Returns the session like [login].
  @override
  Future<SessionModel> register(SignUpParams params) async => _session(
    await _api.postWithHeadersApiService(
      url: ApiEndpoints.register,
      body: SignUpRequestModel.fromEntity(
        params,
        version: _appInfo.version,
      ).toJson(),
    ),
  );

  /// `data: {token, type}`; `token` is the single-use `otpToken`.
  @override
  Future<String> verifyOtp(VerifyOtpParams params) async {
    final json = await _api.postApiService(
      url: ApiEndpoints.otpVerify,
      body: VerifyOtpRequestModel.fromEntity(params).toJson(),
    );
    final token = _map(_map(json)['data'])['token'];
    if (token == null) throw DataFormatException(appL10n.kSomethingWentWrong);
    return '$token';
  }

  /// Sends (or replaces) the code for [ResendOtpParams.purpose].
  @override
  Future<String> resendOtp(ResendOtpParams params) async => _message(
    await _api.postApiService(
      url: ApiEndpoints.otpCreate,
      body: ResendOtpRequestModel.fromEntity(params).toJson(),
    ),
  );

  /// Forgot password step 1: send the `FP` code.
  @override
  Future<String> forgotPassword(String mobile) => resendOtp(
    ResendOtpParams(mobile: mobile, purpose: OtpPurpose.resetPassword),
  );

  @override
  Future<String> resetPassword(ResetPasswordParams params) async =>
      _readableMessage(
        await _api.postApiService(
          url: ApiEndpoints.resetPassword,
          body: ResetPasswordRequestModel.fromEntity(params).toJson(),
        ),
      );

  @override
  Future<void> logout() => _api.postApiService(url: ApiEndpoints.logout);
}
