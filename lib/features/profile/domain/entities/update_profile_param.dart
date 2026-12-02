import 'package:meta/meta.dart';

/// A partial profile update (`PUT /api/users`): only the non-null fields are
/// sent. A new [mobile] needs the [otpToken] from verifying it (`UU` code).
@immutable
class UpdateProfileParams {
  const UpdateProfileParams({
    this.fullName,
    this.profilePic,
    this.email,
    this.mobile,
    this.otpToken,
  });

  final String? fullName;

  /// Photo URL; `null` leaves the photo unchanged.
  final String? profilePic;

  /// New email (must be unused).
  final String? email;

  /// New mobile with country code, the same string the code was sent to.
  final String? mobile;

  /// From `/api/otp/verify` for [mobile].
  final String? otpToken;
}
