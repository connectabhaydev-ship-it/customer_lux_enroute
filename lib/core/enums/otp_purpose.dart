/// Why a one-time code is being verified (one common verify screen).
enum OtpPurpose {
  /// After sign-up: verifying the email signs the user in.
  signUp,

  /// After "forgot password": verifying returns a reset token.
  resetPassword,
}
