import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../domain/entities/sign_up_param.dart';
import '../../domain/entities/social_login_param.dart';

/// Route `extra` for [VerifyOtpScreen] (one common verify screen).
@immutable
class VerifyOtpArgs {
  const VerifyOtpArgs({
    required this.recipient,
    required this.purpose,
    this.channel = OtpChannel.email,
    this.signUp,
    this.socialLogin,
  });

  /// Email or phone number the code was sent to (see [channel]).
  final String recipient;
  final OtpPurpose purpose;
  final OtpChannel channel;

  /// The sign-up form, registered once the code is verified
  /// ([OtpPurpose.signUp] only).
  final SignUpParams? signUp;

  /// Social sign-up: the provider account, logged in with the verified
  /// mobile once the code is verified ([OtpPurpose.signUp] only).
  final SocialLoginParams? socialLogin;
}
