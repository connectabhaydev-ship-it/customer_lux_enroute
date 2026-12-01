import 'package:meta/meta.dart';

import '../../../domain/entities/reset_password_param.dart';

@immutable
class ResetPasswordRequestModel extends ResetPasswordParams {
  ResetPasswordRequestModel.fromEntity(ResetPasswordParams p)
    : super(resetToken: p.resetToken, password: p.password);

  Map<String, dynamic> toJson() => {
    'resetToken': resetToken,
    'password': password,
  };
}
