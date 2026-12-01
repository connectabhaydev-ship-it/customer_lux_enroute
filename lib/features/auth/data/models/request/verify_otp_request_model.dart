import 'package:meta/meta.dart';

import '../../../domain/entities/verify_otp_param.dart';

@immutable
class VerifyOtpRequestModel extends VerifyOtpParams {
  VerifyOtpRequestModel.fromEntity(VerifyOtpParams p)
    : super(email: p.email, otp: p.otp, purpose: p.purpose);

  Map<String, dynamic> toJson() => {'email': email.trim(), 'otp': otp};
}
