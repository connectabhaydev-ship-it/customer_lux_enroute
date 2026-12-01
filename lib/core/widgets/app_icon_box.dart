import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// White rounded box with a hairline border and card shadow around an icon
/// or logo (design: profile menu icons, payment card logos).
class AppIconBox extends StatelessWidget {
  const AppIconBox({
    required this.child,
    this.size = AppSizes.menuIconBox,
    super.key,
  });

  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: AppSpacing.allXs,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderHairline,
        ),
        boxShadow: AppElevation.shadows(AppElevation.card, colors.shadow),
      ),
      child: child,
    );
  }
}
