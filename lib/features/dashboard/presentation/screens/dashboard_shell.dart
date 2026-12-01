import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Signed-in shell: hosts the tab pages ([navigationShell], kept alive by
/// `StatefulShellRoute.indexedStack`) above [AppBottomNavBar].
class DashboardShell extends StatelessWidget {
  const DashboardShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) => navigationShell.goBranch(
    index,
    // Tapping the open tab again returns it to its first page.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: DashboardWidgetKeys.page,
      padded: false,
      // Tabs own their top inset (Profile draws behind the status bar).
      safeTop: false,
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTap,
        // Order matches the branches in DashboardRoutes.
        items: [
          AppNavItem(icon: Assets.svgs.home, label: l10n.kHome, id: 'home'),
          AppNavItem(
            icon: Assets.svgs.clock,
            label: l10n.kTripHistory,
            id: 'tripHistory',
          ),
          AppNavItem(
            icon: Assets.svgs.profile,
            label: l10n.kProfile,
            id: 'profile',
          ),
        ],
      ),
    );
  }
}
