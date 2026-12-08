import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/services.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../profile/presentation/bloc/profile/profile_cubit.dart';

/// Signed-in shell: hosts the tab pages ([navigationShell], kept alive by
/// `StatefulShellRoute.indexedStack`) above [AppBottomNavBar].
class DashboardShell extends StatefulWidget {
  const DashboardShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    // Ask for the permissions the app needs once the rider reaches the
    // dashboard, after the first frame so the dialogs show over it.
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestPermissions());
    // TODO(api): sync the icon badge (`BaseAppBadgeService.sync`) from
    // `GET /api/notification/unread-count` here and on resume, once the
    // backend opens it to customers (admin-only in Postman today).
  }

  /// One after another so system dialogs never stack: location (pickup,
  /// map; shares the Home map's open request), then notifications (ride
  /// updates). The OS shows each dialog only until it's answered.
  Future<void> _requestPermissions() async {
    await getIt<BaseLocationService>().requestPermission();
    await getIt<BaseNotificationService>().requestPermission();
  }

  void _onTap(int index) => navigationShell.goBranch(
    index,
    // Tapping the open tab again returns it to its first page.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Above the tabs so it outlives tab switches. At dashboard start the
    // profile is fetched only if no user is stored; otherwise it's read from
    // the stored session.
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..load(),
      child: AppScaffold(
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
      ),
    );
  }
}
