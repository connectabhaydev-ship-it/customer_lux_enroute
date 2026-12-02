import 'package:meta/meta.dart';

import '../../../domain/entities/login_param.dart';

@immutable
class LoginRequestModel extends LoginParams {
  LoginRequestModel.fromEntity(LoginParams p, {required this.version})
    : super(email: p.email, password: p.password);

  /// Installed app version (`BaseAppInfoService.version`).
  final String version;

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'password': password,
    // TODO(auth): send `deviceToken` once push notifications are set up.
    'version': version,
  };
}
