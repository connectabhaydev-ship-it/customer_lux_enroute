import 'package:flutter/material.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';

/// One tab of [AppBottomNavBar].
@immutable
class AppNavItem {
  const AppNavItem({required this.icon, required this.label, required this.id});

  /// A provided SVG (tinted by the bar).
  final SvgGenImage icon;
  final String label;

  /// Stable id for the widget key (`common_bottomNav_tab_<id>`).
  final String id;
}

/// Bottom navigation (design: Home / Trip History / Profile). The active tab
/// is yellow with an indicator bar on top; others are black.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.navigationBarHeight,
          child: Row(
            children: [
              for (final (i, item) in items.indexed)
                Expanded(
                  child: Semantics(
                    selected: i == currentIndex,
                    child: PressableContainer(
                      key: CommonWidgetKeys.bottomNavTab(item.id),
                      onTap: () => onTap(i),
                      child: _Tab(
                        item: item,
                        active: i == currentIndex,
                        colors: colors,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.active, required this.colors});

  final AppNavItem item;
  final bool active;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final color = active ? colors.tertiary : colors.onSurface;
    return Column(
      children: [
        AnimatedContainer(
          duration: AppMotion.fast,
          width: AppSizes.navIndicatorWidth,
          height: AppSizes.navIndicatorHeight,
          decoration: BoxDecoration(
            color: active ? colors.tertiary : Colors.transparent,
            borderRadius: const BorderRadius.vertical(
              bottom: AppRadius.radiusXs,
            ),
          ),
        ),
        const Spacer(),
        SizedBox.square(
          dimension: AppSizes.iconMd,
          child: item.icon.svg(
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
        ),
        AppSpacing.vGapXs,
        Text(
          item.label,
          style: context.text.labelMedium?.copyWith(color: color),
        ),
        const Spacer(),
      ],
    );
  }
}
