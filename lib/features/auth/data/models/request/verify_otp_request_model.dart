import 'package:meta/meta.dart';

import '../../../../../core/extensions/string_extensions.dart';

import '../../../domain/entities/verify_otp_param.dart';

@immutable
class VerifyOtpRequestModel extends VerifyOtpParams {
  VerifyOtpRequestModel.fromEntity(VerifyOtpParams p)
    : super(mobile: p.mobile, otp: p.otp, purpose: p.purpose);

  /// The API takes `otp` as a number; the field only accepts digits.
  Map<String, dynamic> toJson() => {
    'mobile': mobile.toApiMobile,
    'otp': int.tryParse(otp) ?? otp,
    'type': purpose.apiCode,
  };
}
