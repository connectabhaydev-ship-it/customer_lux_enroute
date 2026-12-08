import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../widgets/auth_logo.dart';
import '../widgets/social_sign_in_buttons.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

/// First screen when signed out (design: "Your ride, planned ahead").
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const String routeName = '/welcome';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: AuthWidgetKeys.welcomePage,
      padded: false,
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: AppSpacing.screenWithVertical,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Equal spacers above and below centre the content.
                  const Spacer(),
                  const AuthLogo(),
                  AppSpacing.vGapXl,
                  // Design intro (title, subtitle, illustration) as one provided
                  // SVG; screen readers get the same text from l10n.
                  Semantics(
                    label:
                        '${l10n.kWelcomeTitleStart} ${l10n.kWelcomeTitleAccent}. '
                        '${l10n.kWelcomeSubtitle}',
                    child: ExcludeSemantics(
                      child: AspectRatio(
                        aspectRatio: AppSizes.welcomeIntroAspectRatio,
                        child: UniversalImage(
                          path: Assets.svgs.welcomeIntro.path,
                        ),
                      ),
                    ),
                  ),
                  AppSpacing.vGapXxxl,
                  AppButton.secondary(
                    key: AuthWidgetKeys.welcomeEmailButton,
                    label: l10n.kContinueWithEmail,
                    icon: UniversalImage(path: Assets.svgs.email.path),
                    height: AppSizes.socialButtonHeight,
                    onPressed: () => context.push(LoginScreen.routeName),
                  ),
                  AppSpacing.vGapSmd,
                  AppDividerText(text: l10n.kOr, showLines: false),
                  AppSpacing.vGapSmd,
                  const SocialSignInButtons(
                    appleKey: AuthWidgetKeys.welcomeAppleButton,
                    googleKey: AuthWidgetKeys.welcomeGoogleButton,
                  ),
                  AppSpacing.vGapMd,
                  AppRichTextLink(
                    key: AuthWidgetKeys.welcomeSignUpLink,
                    text: l10n.kNoAccount,
                    linkText: l10n.kSignUp,
                    onTap: () => context.push(SignUpScreen.routeName),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
