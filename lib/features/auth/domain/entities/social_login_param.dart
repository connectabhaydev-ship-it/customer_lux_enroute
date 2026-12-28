import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/social_auth_service/social_account.dart';

/// `POST /api/auth/social/login`. Step 1 has no [mobile] / [otpToken]; a new
/// rider (`isNewUser: true`) repeats the call with both (step 2).
@immutable
class SocialLoginParams {
  const SocialLoginParams({
    required this.provider,
    required this.providerId,
    this.email,
    this.firstName,
    this.profilePic,
    this.mobile,
    this.otpToken,
    this.idToken,
  });

  SocialLoginParams.fromAccount(SocialAccount a)
    : this(
        provider: a.provider,
        providerId: a.id,
        email: a.email,
        firstName: a.name,
        profilePic: a.photoUrl,
        idToken: a.idToken,
      );

  final SocialProvider provider;

  /// Sent as `googleId` / `appleId` ([SocialProvider.idField]).
  final String providerId;
  final String? email;
  final String? firstName;
  final String? profilePic;

  /// Step 2: with country code.
  final String? mobile;

  /// Step 2: from verifying the `UR` code.
  final String? otpToken;

  /// Provider ID token; sent on both calls. Optional for now on the API.
  final String? idToken;

  SocialLoginParams withMobile(String mobile, String otpToken) =>
      SocialLoginParams(
        provider: provider,
        providerId: providerId,
        email: email,
        firstName: firstName,
        profilePic: profilePic,
        mobile: mobile,
        otpToken: otpToken,
        idToken: idToken,
      );
}
