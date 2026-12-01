import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../generated/assets.gen.dart';

/// Matches the native splash exactly (black, logo centred at the same size),
/// so the hand-over from the native launch screen is seamless.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const String routeName = '/splash';

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: SplashWidgetKeys.page,
        backgroundColor: context.colors.primary,
        body: Center(
          child: Semantics(
            key: SplashWidgetKeys.appNameText,
            label: EnvironmentConfig.instance.appName,
            image: true,
            child: Assets.images.appLogo.image(
              width: AppSizes.splashLogo,
              height: AppSizes.splashLogo,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
