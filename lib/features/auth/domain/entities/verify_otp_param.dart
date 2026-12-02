import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

@immutable
class VerifyOtpParams {
  const VerifyOtpParams({
    required this.mobile,
    required this.otp,
    required this.purpose,
  });

  /// With country code, as entered for `/api/otp/create`.
  final String mobile;
  final String otp;
  final OtpPurpose purpose;
}
