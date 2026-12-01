import 'package:flutter/foundation.dart';

import '../../domain/entities/otp_purpose.dart';

/// Route `extra` for [VerifyOtpScreen] (one common verify screen).
@immutable
class VerifyOtpArgs {
  const VerifyOtpArgs({
    required this.email,
    required this.purpose,
    this.channel = OtpChannel.email,
  });

  final String email;
  final OtpPurpose purpose;
  final OtpChannel channel;
}
