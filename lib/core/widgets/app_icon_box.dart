import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// White rounded box with a hairline border and card shadow around an icon
/// or logo (design: profile menu icons, payment card logos).
class AppIconBox extends StatelessWidget {
  const AppIconBox({
    required this.child,
    this.size = AppSizes.menuIconBox,
    this.height,
    this.elevated = true,
    super.key,
  });

  final Widget child;
  final double size;

  /// Null = square ([size]); set it for a wide box (trip card car image).
  final double? height;

  /// False = no card shadow, border only (trip card car image).
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: height ?? size,
      alignment: Alignment.center,
      padding: AppSpacing.allXs,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderHairline,
        ),
        boxShadow: elevated
            ? AppElevation.shadows(AppElevation.card, colors.shadow)
            : null,
      ),
      child: child,
    );
  }
}
