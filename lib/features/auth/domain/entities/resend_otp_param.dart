import 'package:meta/meta.dart';

import 'otp_purpose.dart';

@immutable
class ResendOtpParams {
  const ResendOtpParams({required this.email, required this.purpose});
  final String email;
  final OtpPurpose purpose;
}
