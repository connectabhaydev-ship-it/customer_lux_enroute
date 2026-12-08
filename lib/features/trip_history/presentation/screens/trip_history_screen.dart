import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/trip_entity.dart';
import '../bloc/trip_history_cubit.dart';
import '../bloc/trip_history_state.dart';
import '../widgets/trip_card.dart';
import 'trip_details_screen.dart';

/// Trip History tab of the dashboard: Upcoming / Past switch and trip cards,
/// or an empty state when a list has no trips. Cached trips show at once and
/// are refreshed silently (also on pull to refresh); a skeleton shows only
/// while nothing is stored.
class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({this.initialTab, super.key});

  /// Tab to show, from the `tab` query parameter (null = keep the current).
  final TripHistoryTab? initialTab;

  static const String routeName = '/trip-history';
  static const String tabParam = 'tab';

  /// `/trip-history?tab=<tab>`.
  static String location(TripHistoryTab tab) =>
      Uri(path: routeName, queryParameters: {tabParam: tab.name}).toString();

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  // Visual-only: nothing else reads the selected tab.
  late final _tab = ValueNotifier(widget.initialTab ?? TripHistoryTab.upcoming);

  @override
  void didUpdateWidget(TripHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The tab stays alive, so a new `?tab=` arrives as an update.
    if (widget.initialTab case final tab?) _tab.value = tab;
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The dashboard keeps this tab alive, so the cubit outlives tab switches.
    return BlocProvider(
      create: (_) => getIt<TripHistoryCubit>()..load(),
      child: BlocListener<TripHistoryCubit, TripHistoryState>(
        listenWhen: (a, b) => a.errorMessage != b.errorMessage,
        listener: (_, state) {
          final message = state.errorMessage;
          if (message != null) alertService.showErrorMessage(message);
        },
        child: AppScaffold(
          key: TripHistoryWidgetKeys.page,
          appBar: AppAppBar(title: l10n.kTripHistory, centerTitle: true),
          body: ValueListenableBuilder<TripHistoryTab>(
            valueListenable: _tab,
            builder: (context, tab, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSegmentedControl<TripHistoryTab>(
                  key: TripHistoryWidgetKeys.tabsSegmented,
                  selected: tab,
                  onChanged: (value) => _tab.value = value,
                  segments: [
                    for (final t in TripHistoryTab.values)
                      AppSegment(value: t, label: t.label(l10n), id: t.name),
                  ],
                ),
                Expanded(
                  child: BlocBuilder<TripHistoryCubit, TripHistoryState>(
                    builder: (context, state) => AppAnimatedSwitcher(
                      child: switch (tab) {
                        TripHistoryTab.upcoming => _TripList(
                          key: TripHistoryWidgetKeys.upcomingList,
                          tab: TripHistoryTab.upcoming,
                          trips: state.upcoming,
                          loading: state.isFirstLoad,
                          empty: AppEmptyState(
                            key: TripHistoryWidgetKeys.upcomingEmptyState,
                            physics: const AlwaysScrollableScrollPhysics(),
                            image: UniversalImage(
                              path: Assets.images.noHistory.path,
                            ),
                            title: l10n.kNoUpcomingRides,
                            message: l10n.kNoUpcomingRidesMessage,
                          ),
                        ),
                        TripHistoryTab.past => _TripList(
                          key: TripHistoryWidgetKeys.pastList,
                          tab: TripHistoryTab.past,
                          trips: state.past,
                          loading: state.isFirstLoad,
                          empty: AppEmptyState(
                            key: TripHistoryWidgetKeys.pastEmptyState,
                            physics: const AlwaysScrollableScrollPhysics(),
                            image: UniversalImage(
                              path: Assets.images.noHistory.path,
                            ),
                            title: l10n.kNoPastRides,
                            message: l10n.kNoPastRidesMessage,
                          ),
                        ),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Trip cards, or [empty] when there are none; placeholder cards under a
/// skeleton while [loading]. Loaded or empty lists can be pulled to refresh
/// [tab] only, silently (shown trips stay until the new ones arrive).
class _TripList extends StatelessWidget {
  const _TripList({
    required this.trips,
    required this.empty,
    required this.loading,
    required this.tab,
    required super.key,
  });

  final List<TripEntity> trips;
  final Widget empty;
  final bool loading;

  /// The tab this list shows; pull to refresh reloads only this one.
  final TripHistoryTab tab;

  static final List<TripEntity> _placeholders = List.unmodifiable([
    for (var i = 0; i < AppConstants.skeletonItemCount; i++)
      TripEntity(
        id: '$i',
        vehicleType: AppStrings.emptyValue,
        durationMinutes: 0,
        distanceKm: 0,
        fare: 0,
        currencyCode: AppConstants.currencyCode,
        pickupAddress: AppStrings.emptyValue,
        dropOffAddress: AppStrings.emptyValue,
        scheduledAt: DateTime.fromMillisecondsSinceEpoch(0),
        status: TripStatus.driverPending,
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return ListView.separated(
        padding: AppSpacing.vMd,
        itemCount: _placeholders.length,
        separatorBuilder: (_, _) => AppSpacing.vGapMd,
        itemBuilder: (_, i) =>
            TripCard(trip: _placeholders[i], onViewDetails: () {}),
      ).skeletonize();
    }
    final Widget list = trips.isEmpty
        ? empty
        : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.vMd,
            itemCount: trips.length,
            separatorBuilder: (_, _) => AppSpacing.vGapMd,
            itemBuilder: (context, i) => EntranceAnimation(
              delay: AppMotion.stagger(i),
              child: TripCard(
                key: TripHistoryWidgetKeys.tripCard(trips[i].id),
                trip: trips[i],
                onViewDetails: () =>
                    context.push(TripDetailsScreen.routeName, extra: trips[i]),
              ),
            ),
          );
    return list.withPullToRefresh(
      onRefresh: () => context.read<TripHistoryCubit>().refresh(tab),
    );
  }
}
