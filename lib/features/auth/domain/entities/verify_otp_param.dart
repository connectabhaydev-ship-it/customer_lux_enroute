import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

@immutable
class VerifyOtpParams {
  const VerifyOtpParams({
    required this.email,
    required this.otp,
    required this.purpose,
  });
  final String email;
  final String otp;
  final OtpPurpose purpose;
}
