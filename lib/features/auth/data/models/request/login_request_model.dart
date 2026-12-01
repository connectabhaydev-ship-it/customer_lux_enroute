import 'package:meta/meta.dart';

import '../../../domain/entities/login_param.dart';

@immutable
class LoginRequestModel extends LoginParams {
  LoginRequestModel.fromEntity(LoginParams p)
    : super(email: p.email, password: p.password);

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'password': password,
  };
}
