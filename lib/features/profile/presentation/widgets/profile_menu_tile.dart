import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Profile menu card (design: grey rounded card, icon in a white box, title,
/// chevron). [destructive] tints the card and title red and fills the icon box red
/// with a white glyph (Logout).
class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    required this.iconPath,
    required this.title,
    required this.onTap,
    this.showChevron = true,
    this.destructive = false,
    this.trailing,
    super.key,
  });

  /// Provided SVG asset path (`Assets.svgs.x.path`).
  final String iconPath;
  final String title;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool destructive;

  /// Shown before the chevron (e.g. the Messages unread count).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = destructive ? colors.error : null;
    return PressableContainer(
      onTap: onTap,
      child: Container(
        // 40 icon box + 2 × 8 = 56 tall.
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color:
              accent?.withValues(alpha: AppOpacity.badgeTint) ??
              colors.surfaceContainerHighest,
          borderRadius: AppRadius.rLg,
          border: Border.all(
            color:
                accent?.withValues(alpha: AppOpacity.toneBorder) ??
                colors.outlineVariant,
            width: AppSizes.borderHairline,
          ),
        ),
        child: Row(
          children: [
            AppIconBox(
              size: AppSizes.menuIconBoxSm,
              color: accent,
              child: UniversalImage(
                path: iconPath,
                // The logout glyph fills its whole viewBox (others have inner
                // padding), so it's drawn smaller to match the design.
                width: accent == null ? AppSizes.iconMd : AppSizes.iconXs,
                height: accent == null ? AppSizes.iconMd : AppSizes.iconXs,
                // White glyph on the red box (Logout).
                color: accent == null ? null : colors.onError,
              ),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyLarge?.copyWith(
                  color: accent ?? colors.onSurface,
                ),
              ),
            ),
            if (trailing case final widget?) ...[widget, AppSpacing.hGapSm],
            if (showChevron)
              UniversalImage(
                path: Assets.svgs.arrowRight.path,
                // Design: #0F0F0F at 50%.
                color:
                    accent ??
                    colors.inverseSurface.withValues(
                      alpha: AppOpacity.halfEmphasis,
                    ),
              ),
          ],
        ),
      ),
    );
  }
}
