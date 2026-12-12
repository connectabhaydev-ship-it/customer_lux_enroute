import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/services.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../auth/domain/use_cases/auth_use_case.dart';
import '../../../profile/domain/use_cases/card_use_case.dart';
import '../../../profile/presentation/bloc/profile/profile_cubit.dart';
import '../../../trip_history/presentation/bloc/trip_history_cubit.dart';
import '../widgets/on_trip_cards.dart';

/// Signed-in shell: hosts the tab pages ([navigationShell], kept alive by
/// `StatefulShellRoute.indexedStack`) above [AppBottomNavBar], with the
/// ride under way floating over every tab ([OnTripCards]).
class DashboardShell extends StatefulWidget {
  const DashboardShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  /// Height of the floating ride card (0 = none). Tabs get it as their
  /// bottom inset, so their content scrolls clear of it.
  final _cardHeight = ValueNotifier<double>(0);

  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    // Stored cards into memory (no API call), so Payment and Ride Summary
    // open without a skeleton.
    unawaited(getIt<CardUseCase>().warmUp());
    // Ask for the permissions the app needs once the rider reaches the
    // dashboard, after the first frame so the dialogs show over it.
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestPermissions());
    // The Profile header shows this photo: load it now, so opening the tab
    // doesn't show a placeholder while it downloads or decodes.
    unawaited(
      UiUtils.precacheNetworkImage(
        getIt<AuthUseCase>().currentUser?.profilePic,
      ),
    );
    // TODO(api): sync the icon badge (`BaseAppBadgeService.sync`) from
    // `GET /api/notification/unread-count` here and on resume, once the
    // backend opens it to customers (admin-only in Postman today).
  }

  @override
  void dispose() {
    _cardHeight.dispose();
    super.dispose();
  }

  void _onCardSize(Size size) {
    if (mounted) _cardHeight.value = size.height;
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
    // the stored session. Trips likewise; Trip History shares the cubit.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ProfileCubit>()..load()),
        BlocProvider(
          create: (_) {
            final cubit = getIt<TripHistoryCubit>();
            unawaited(cubit.loadIfEmpty());
            return cubit;
          },
        ),
      ],
      child: AppScaffold(
        key: DashboardWidgetKeys.page,
        padded: false,
        // Tabs own their top inset (Profile draws behind the status bar).
        safeTop: false,
        body: Stack(
          children: [
            Positioned.fill(
              child: ValueListenableBuilder<double>(
                valueListenable: _cardHeight,
                builder: (context, height, child) {
                  final media = MediaQuery.of(context);
                  return MediaQuery(
                    data: media.copyWith(
                      padding: media.padding.copyWith(
                        bottom: media.padding.bottom + height,
                      ),
                    ),
                    child: child!,
                  );
                },
                child: navigationShell,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: MeasureSize(
                onChange: _onCardSize,
                child: const OnTripCards(),
              ),
            ),
          ],
        ),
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
