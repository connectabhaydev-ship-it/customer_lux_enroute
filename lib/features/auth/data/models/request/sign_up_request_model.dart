import 'package:meta/meta.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/extensions/map_extensions.dart';
import '../../../../../core/extensions/string_extensions.dart';
import '../../../domain/entities/sign_up_param.dart';

/// Body for `POST /api/users` (register).
@immutable
class SignUpRequestModel extends SignUpParams {
  SignUpRequestModel.fromEntity(
    SignUpParams p, {
    required this.version,
    this.deviceToken,
  }) : super(
         fullName: p.fullName,
         email: p.email,
         phone: p.phone,
         password: p.password,
         otpToken: p.otpToken,
       );

  /// Installed app version (`BaseAppInfoService.version`).
  final String version;

  /// FCM token for push (`BaseNotificationService.deviceToken`). Required by
  /// the API, so a placeholder is sent when there is none.
  final String? deviceToken;

  /// The API's user type for email/password accounts.
  static const String _userType = 'app';

  Map<String, dynamic> toJson() => <String, dynamic>{
    'userType': _userType,
    'firstName': fullName.trim(),
    'email': email.trim(),
    'mobile': phone.toApiMobile,
    'password': password,
    // The verify API returns the token as a number.
    'otpToken': int.tryParse(otpToken) ?? otpToken,
    'deviceToken': deviceToken ?? AppConstants.placeholderDeviceToken,
    // TODO(auth): send `referralCode` once the design adds the field.
    'version': version,
  }.removeNullOrEmpty();
}
