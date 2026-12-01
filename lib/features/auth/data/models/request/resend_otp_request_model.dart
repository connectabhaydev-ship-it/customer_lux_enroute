import 'package:meta/meta.dart';

import '../../../domain/entities/resend_otp_param.dart';

@immutable
class ResendOtpRequestModel extends ResendOtpParams {
  ResendOtpRequestModel.fromEntity(ResendOtpParams p)
    : super(email: p.email, purpose: p.purpose);

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'purpose': purpose.name,
  };
}
