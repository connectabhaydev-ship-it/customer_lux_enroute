import 'package:meta/meta.dart';

import '../../../../../core/extensions/map_extensions.dart';
import '../../../domain/entities/sign_up_param.dart';

@immutable
class SignUpRequestModel extends SignUpParams {
  SignUpRequestModel.fromEntity(SignUpParams p)
    : super(
        fullName: p.fullName,
        email: p.email,
        phone: p.phone,
        password: p.password,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'fullName': fullName.trim(),
    'email': email.trim(),
    'phone': phone.trim(),
    'password': password,
  }.removeNullOrEmpty();
}
