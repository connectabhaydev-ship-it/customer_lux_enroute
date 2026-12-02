import 'package:meta/meta.dart';

import '../../../../../core/extensions/string_extensions.dart';

import '../../../domain/entities/resend_otp_param.dart';

@immutable
class ResendOtpRequestModel extends ResendOtpParams {
  ResendOtpRequestModel.fromEntity(ResendOtpParams p)
    : super(mobile: p.mobile, purpose: p.purpose);

  Map<String, dynamic> toJson() => {
    'mobile': mobile.toApiMobile,
    'type': purpose.apiCode,
  };
}
