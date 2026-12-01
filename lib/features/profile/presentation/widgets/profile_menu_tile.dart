import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Profile menu row (design: icon in a white rounded box, title, optional
/// chevron in a gray square). [destructive] paints the title red (Logout).
class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    required this.iconPath,
    required this.title,
    required this.onTap,
    this.showChevron = true,
    this.destructive = false,
    super.key,
  });

  /// Provided SVG asset path (`Assets.svgs.x.path`).
  final String iconPath;
  final String title;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableContainer(
      onTap: onTap,
      pressedScale: PressableContainer.noScale,
      child: Padding(
        padding: AppSpacing.vMd,
        child: Row(
          children: [
            Container(
              width: AppSizes.menuIconBox,
              height: AppSizes.menuIconBox,
              alignment: Alignment.center,
              padding: AppSpacing.allXs,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.card,
                border: Border.all(
                  color: colors.outlineVariant,
                  width: AppSizes.borderHairline,
                ),
                boxShadow: AppElevation.shadows(
                  AppElevation.card,
                  colors.shadow,
                ),
              ),
              child: UniversalImage(path: iconPath),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyLarge?.copyWith(
                  color: destructive ? colors.error : colors.onSurface,
                ),
              ),
            ),
            if (showChevron)
              Container(
                width: AppSizes.menuChevronBox,
                height: AppSizes.menuChevronBox,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: AppRadius.rXs,
                  border: Border.all(
                    color: colors.outlineVariant,
                    width: AppSizes.borderThin,
                  ),
                ),
                child: UniversalImage(path: Assets.svgs.arrowRight.path),
              ),
          ],
        ),
      ),
    );
  }
}
