import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';

/// Outline of an [AppTile].
enum AppTileShape {
  /// Fully rounded (design: saved / recent places).
  pill,

  /// Card corners (design: payment methods, help options).
  card,
}

/// A light-gray tile: optional leading icon, title, optional subtitle and
/// optional trailing widget. Tappable when [onTap] is set (press effect).
///
/// ```dart
/// AppTile(leading: Assets.svgs.locationPin.svg(), title: 'Home', subtitle: address, onTap: …)
/// AppTile(shape: AppTileShape.card, leading: bankLogo, title: bank, subtitle: masked, trailing: …)
/// ```
class AppTile extends StatelessWidget {
  const AppTile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.shape = AppTileShape.pill,
    this.leadingSize = AppSizes.iconMd,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// A provided asset widget or image, in a [leadingSize] box.
  final Widget? leading;

  /// Box size for [leading] (e.g. [AppSizes.menuIconBox] for a card logo).
  final double leadingSize;
  final Widget? trailing;
  final VoidCallback? onTap;
  final AppTileShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tile = Container(
      constraints: const BoxConstraints(minHeight: AppSizes.listTileHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: shape == AppTileShape.pill
            ? AppRadius.rFull
            : AppRadius.card,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            IconTheme(
              data: IconThemeData(
                color: colors.onSurface,
                size: AppSizes.iconMd,
              ),
              child: SizedBox.square(dimension: leadingSize, child: leading),
            ),
            AppSpacing.hGapMd,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  AppSpacing.vGapXxs,
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[AppSpacing.hGapMd, trailing!],
        ],
      ),
    );
    return onTap == null
        ? tile
        : MergeSemantics(
            child: PressableContainer(onTap: onTap, child: tile),
          );
  }
}
