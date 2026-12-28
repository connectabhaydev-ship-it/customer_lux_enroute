import 'package:meta/meta.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/extensions/map_extensions.dart';
import '../../../../../core/extensions/string_extensions.dart';
import '../../../domain/entities/social_login_param.dart';

/// Body for `POST /api/v1/auth/social/login`.
@immutable
class SocialLoginRequestModel extends SocialLoginParams {
  SocialLoginRequestModel.fromEntity(
    SocialLoginParams p, {
    required this.version,
    this.deviceToken,
  }) : super(
         provider: p.provider,
         providerId: p.providerId,
         email: p.email,
         firstName: p.firstName,
         profilePic: p.profilePic,
         mobile: p.mobile,
         otpToken: p.otpToken,
         idToken: p.idToken,
       );

  /// Installed app version (`BaseAppInfoService.version`).
  final String version;

  /// FCM token; required by the API, so a placeholder is sent when missing.
  final String? deviceToken;

  Map<String, dynamic> toJson() {
    final token = otpToken;
    return <String, dynamic>{
      'userType': provider.apiCode,
      // The API takes the id and verified email from `idToken`; the raw
      // id and email stay until the token becomes required.
      'idToken': idToken,
      provider.idField: providerId,
      'email': email?.trim(),
      'firstName': firstName?.trim(),
      'profilePic': profilePic,
      'mobile': mobile?.toApiMobile,
      // The verify API returns the token as a number.
      'otpToken': token == null ? null : int.tryParse(token) ?? token,
      'deviceToken': deviceToken ?? AppConstants.placeholderDeviceToken,
      // TODO(auth): send `referralCode` once the design adds the field.
      'version': version,
    }.removeNullOrEmpty();
  }
}
