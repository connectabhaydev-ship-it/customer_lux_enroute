import 'package:meta/meta.dart';

import '../../../../../core/extensions/string_extensions.dart';
import '../../../domain/entities/sign_up_param.dart';

/// Body for `POST /api/users/verify`: is the email or mobile already taken?
@immutable
class UserAvailabilityRequestModel {
  const UserAvailabilityRequestModel({
    required this.email,
    required this.mobile,
  });

  UserAvailabilityRequestModel.fromEntity(SignUpParams p)
    : this(email: p.email, mobile: p.phone);

  final String email;
  final String mobile;

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'mobile': mobile.toApiMobile,
  };
}
