import 'package:flutter/material.dart';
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
    final title = context.text.headlineLarge;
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
                  const AuthLogo(),
                  AppSpacing.vGapXl,
                  Text.rich(
                    TextSpan(
                      style: title,
                      children: [
                        TextSpan(text: '${l10n.kWelcomeTitleStart}\n'),
                        TextSpan(
                          text: l10n.kWelcomeTitleAccent,
                          style: title?.copyWith(
                            color: context.colors.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.vGapSm,
                  Text(
                    l10n.kWelcomeSubtitle,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  AppSpacing.vGapXl,
                  AppButton.secondary(
                    key: AuthWidgetKeys.welcomeEmailButton,
                    label: l10n.kContinueWithEmail,
                    icon: Assets.svgs.email.svg(),
                    height: AppSizes.socialButtonHeight,
                    onPressed: () => context.push(LoginScreen.routeName),
                  ),
                  AppSpacing.vGapSm,
                  AppDividerText(text: l10n.kOr, showLines: false),
                  AppSpacing.vGapSm,
                  const SocialSignInButtons(
                    appleKey: AuthWidgetKeys.welcomeAppleButton,
                    googleKey: AuthWidgetKeys.welcomeGoogleButton,
                  ),
                  AppSpacing.vGapLg,
                  AppRichTextLink(
                    key: AuthWidgetKeys.welcomeSignUpLink,
                    text: l10n.kNoAccount,
                    linkText: l10n.kSignUp,
                    onTap: () => context.push(SignUpScreen.routeName),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
