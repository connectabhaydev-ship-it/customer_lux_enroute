import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../bloc/social_sign_in/social_sign_in_cubit.dart';
import '../screens/social_phone_screen.dart';

/// Apple + Google sign-in buttons (design: Welcome = full width, stacked;
/// Login = side by side). A returning rider is routed by the auth redirect;
/// a new one adds a verified mobile first ([SocialPhoneScreen]).
class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({
    required this.appleKey,
    required this.googleKey,
    this.compact = false,
    super.key,
  });

  final Key appleKey;
  final Key googleKey;

  /// Side by side with short labels ("Apple" / "Google").
  final bool compact;

  void _onState(BuildContext context, SocialSignInState state) {
    final error = state.errorMessage ?? '';
    if (state.apiStatus.isError && error.isNotEmpty) {
      alertService.showErrorMessage(error);
    }
    final newUser = state.newUser;
    if (state.apiStatus.isSuccess && newUser != null) {
      context.push(SocialPhoneScreen.routeName, extra: newUser);
    }
  }

  /// Until social login launches, or while the provider's setup is missing on
  /// this platform, the button shows "Coming soon".
  void _signIn(BuildContext context, SocialProvider provider) {
    final cubit = context.read<SocialSignInCubit>();
    if (cubit.isAvailable(provider)) {
      cubit.signIn(provider);
    } else {
      alertService.showAlert(context.l10n.kComingSoon);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<SocialSignInCubit>(),
      child: BlocListener<SocialSignInCubit, SocialSignInState>(
        listener: _onState,
        child: BlocBuilder<SocialSignInCubit, SocialSignInState>(
          buildWhen: (a, b) =>
              a.apiStatus != b.apiStatus || a.provider != b.provider,
          builder: (context, state) {
            bool loading(SocialProvider p) =>
                state.apiStatus.isLoading && state.provider == p;
            final apple = AppButton.secondary(
              key: appleKey,
              label: compact ? l10n.kApple : l10n.kContinueWithApple,
              icon: UniversalImage(path: Assets.svgs.apple.path),
              expand: !compact,
              isLoading: loading(SocialProvider.apple),
              onPressed: () => _signIn(context, SocialProvider.apple),
            );
            final google = AppButton.secondary(
              key: googleKey,
              label: compact ? l10n.kGoogle : l10n.kContinueWithGoogle,
              icon: UniversalImage(path: Assets.svgs.google.path),
              expand: !compact,
              isLoading: loading(SocialProvider.google),
              onPressed: () => _signIn(context, SocialProvider.google),
            );
            return compact
                ? Row(
                    children: [
                      Expanded(child: apple),
                      AppSpacing.hGapMd,
                      Expanded(child: google),
                    ],
                  )
                : Column(children: [apple, AppSpacing.vGapMd, google]);
          },
        ),
      ),
    );
  }
}
