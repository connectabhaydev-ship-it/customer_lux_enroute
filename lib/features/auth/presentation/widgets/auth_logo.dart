import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../generated/assets.gen.dart';

/// Lux Enroute logo at the top of auth screens.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Assets.images.appLogo.image(
      height: AppSizes.authLogo,
      excludeFromSemantics: true,
    ),
  );
}
