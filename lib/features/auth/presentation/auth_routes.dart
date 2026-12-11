import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import '../domain/entities/social_login_param.dart';
import 'args/reset_password_args.dart';
import 'args/verify_otp_args.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/social_phone_screen.dart';
import 'screens/verify_otp_screen.dart';
import 'screens/welcome_screen.dart';

/// The auth feature's routes. The app router adds [routes] and uses [public]
/// to redirect: signed out → only these; signed in → never these.
@immutable
abstract final class AuthRoutes {
  const AuthRoutes._();

  static const Set<String> public = {
    WelcomeScreen.routeName,
    LoginScreen.routeName,
    SignUpScreen.routeName,
    VerifyOtpScreen.routeName,
    ForgotPasswordScreen.routeName,
    ResetPasswordScreen.routeName,
    SocialPhoneScreen.routeName,
  };

  static final List<RouteBase> routes = [
    appRoute(
      path: WelcomeScreen.routeName,
      builder: (_, _) => const WelcomeScreen(),
    ),
    appRoute(
      path: LoginScreen.routeName,
      builder: (_, _) => const LoginScreen(),
    ),
    appRoute(
      path: SignUpScreen.routeName,
      builder: (_, _) => const SignUpScreen(),
    ),
    appRoute(
      path: ForgotPasswordScreen.routeName,
      builder: (_, _) => const ForgotPasswordScreen(),
    ),
    appRoute(
      path: VerifyOtpScreen.routeName,
      redirect: requireExtra<VerifyOtpArgs>(WelcomeScreen.routeName),
      builder: (_, state) =>
          VerifyOtpScreen(args: state.extra! as VerifyOtpArgs),
    ),
    appRoute(
      path: ResetPasswordScreen.routeName,
      redirect: requireExtra<ResetPasswordArgs>(WelcomeScreen.routeName),
      builder: (_, state) =>
          ResetPasswordScreen(args: state.extra! as ResetPasswordArgs),
    ),
    appRoute(
      path: SocialPhoneScreen.routeName,
      redirect: requireExtra<SocialLoginParams>(WelcomeScreen.routeName),
      builder: (_, state) =>
          SocialPhoneScreen(account: state.extra! as SocialLoginParams),
    ),
  ];
}
