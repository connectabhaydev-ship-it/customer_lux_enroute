import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for the auth feature (`lib/features/auth`).
/// Every value starts with `auth_`.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class AuthWidgetKeys {
  const AuthWidgetKeys._();

  // ══ Feature: Auth

  // ── Screen: Welcome | lib/features/auth/presentation/screens/welcome_screen.dart
  /// Page root | Scaffold | wait
  static const welcomePage = ValueKey<String>('auth_welcome_page');

  /// "Continue with email" | AppButton | tap
  static const welcomeEmailButton = ValueKey<String>(
    'auth_welcome_emailButton',
  );

  /// "Continue with Apple" | AppButton | tap
  static const welcomeAppleButton = ValueKey<String>(
    'auth_welcome_appleButton',
  );

  /// "Continue with Google" | AppButton | tap
  static const welcomeGoogleButton = ValueKey<String>(
    'auth_welcome_googleButton',
  );

  /// "Sign Up" link | AppTextLink | tap
  static const welcomeSignUpLink = ValueKey<String>('auth_welcome_signUpLink');

  // ── Screen: Login | lib/features/auth/presentation/screens/login_screen.dart
  /// Page root | Scaffold | wait
  static const loginPage = ValueKey<String>('auth_login_page');

  /// Email | EmailField | type
  static const loginEmailField = ValueKey<String>('auth_login_emailField');

  /// Password | PasswordField | type
  static const loginPasswordField = ValueKey<String>(
    'auth_login_passwordField',
  );

  /// "Forgot password?" | AppTextLink | tap
  static const loginForgotPasswordLink = ValueKey<String>(
    'auth_login_forgotPasswordLink',
  );

  /// "Login" | AppButton | tap
  static const loginButton = ValueKey<String>('auth_login_loginButton');

  /// "Apple" | AppButton | tap
  static const loginAppleButton = ValueKey<String>('auth_login_appleButton');

  /// "Google" | AppButton | tap
  static const loginGoogleButton = ValueKey<String>('auth_login_googleButton');

  /// "Sign Up" link | AppTextLink | tap
  static const loginSignUpLink = ValueKey<String>('auth_login_signUpLink');

  /// "Terms of Service" | AppTextLink | tap
  static const termsLink = ValueKey<String>('auth_legal_termsLink');

  /// "Privacy Policy" | AppTextLink | tap
  static const privacyLink = ValueKey<String>('auth_legal_privacyLink');

  // ── Screen: Sign up | lib/features/auth/presentation/screens/sign_up_screen.dart
  /// Page root | Scaffold | wait
  static const signUpPage = ValueKey<String>('auth_signUp_page');

  /// Full name | CustomFormField | type
  static const signUpFullNameField = ValueKey<String>(
    'auth_signUp_fullNameField',
  );

  /// Email | EmailField | type
  static const signUpEmailField = ValueKey<String>('auth_signUp_emailField');

  /// Phone number | PhoneField | type
  static const signUpPhoneField = ValueKey<String>('auth_signUp_phoneField');

  /// Password | PasswordField | type
  static const signUpPasswordField = ValueKey<String>(
    'auth_signUp_passwordField',
  );

  /// Accept terms | AppCheckbox | tap
  static const signUpTermsCheckbox = ValueKey<String>(
    'auth_signUp_termsCheckbox',
  );

  /// "Terms and Conditions" link in the checkbox label | Text | tap | added 2026-12-21
  static const signUpTermsLink = ValueKey<String>('auth_signUp_termsLink');

  /// "Privacy Policy" link in the checkbox label | Text | tap | added 2026-12-21
  static const signUpPrivacyLink = ValueKey<String>('auth_signUp_privacyLink');

  /// "Create Account" | AppButton | tap
  static const signUpCreateAccountButton = ValueKey<String>(
    'auth_signUp_createAccountButton',
  );

  /// "Log in" link | AppTextLink | tap
  static const signUpLoginLink = ValueKey<String>('auth_signUp_loginLink');

  // ── Screen: Verify code (sign-up + reset) | lib/features/auth/presentation/screens/verify_otp_screen.dart
  /// Page root | Scaffold | wait
  static const verifyOtpPage = ValueKey<String>('auth_verifyOtp_page');

  /// "Verify" | AppButton | tap
  static const verifyOtpVerifyButton = ValueKey<String>(
    'auth_verifyOtp_verifyButton',
  );

  /// "Change email" / "Change phone number" | AppTextLink | tap
  static const verifyOtpChangeLink = ValueKey<String>(
    'auth_verifyOtp_changeLink',
  );

  // ── Screen: Forgot password | lib/features/auth/presentation/screens/forgot_password_screen.dart
  /// Page root | Scaffold | wait
  static const forgotPasswordPage = ValueKey<String>(
    'auth_forgotPassword_page',
  );

  /// Phone number | PhoneField | type | added 2026-12-02, renamed from auth_forgotPassword_emailField
  static const forgotPasswordPhoneField = ValueKey<String>(
    'auth_forgotPassword_phoneField',
  );

  /// "Send Verification Code" | AppButton | tap
  static const forgotPasswordSendButton = ValueKey<String>(
    'auth_forgotPassword_sendButton',
  );

  // ── Screen: Reset password | lib/features/auth/presentation/screens/reset_password_screen.dart
  /// Page root | Scaffold | wait
  static const resetPasswordPage = ValueKey<String>('auth_resetPassword_page');

  /// New password | PasswordField | type
  static const resetPasswordField = ValueKey<String>(
    'auth_resetPassword_passwordField',
  );

  /// New password show / hide toggle | PressableContainer | tap | added 2026-12-02
  static const resetPasswordToggle = ValueKey<String>(
    'auth_resetPassword_passwordToggle',
  );

  /// Confirm password | PasswordField.confirm | type
  static const resetPasswordConfirmField = ValueKey<String>(
    'auth_resetPassword_confirmField',
  );

  /// Confirm password show / hide toggle | PressableContainer | tap | added 2026-12-02
  static const resetPasswordConfirmToggle = ValueKey<String>(
    'auth_resetPassword_confirmToggle',
  );

  /// "Reset Password" | AppButton | tap
  static const resetPasswordButton = ValueKey<String>(
    'auth_resetPassword_resetButton',
  );

  // ── Screen: Social phone | lib/features/auth/presentation/screens/social_phone_screen.dart
  /// Page root | Scaffold | wait | added 2026-12-12
  static const socialPhonePage = ValueKey<String>('auth_socialPhone_page');

  /// Phone number | PhoneField | type | added 2026-12-12
  static const socialPhonePhoneField = ValueKey<String>(
    'auth_socialPhone_phoneField',
  );

  /// "Send Verification Code" | AppButton | tap | added 2026-12-12
  static const socialPhoneSendButton = ValueKey<String>(
    'auth_socialPhone_sendButton',
  );
}
