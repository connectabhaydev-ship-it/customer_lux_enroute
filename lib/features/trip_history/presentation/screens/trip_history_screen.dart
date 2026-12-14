import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/mixins/mixins.dart';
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
  void initState() {
    super.initState();
    unawaited(context.read<TripHistoryCubit>().loadOnce());
  }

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
    // TripHistoryCubit comes from DashboardShell (shared with its ride card).
    return BlocListener<TripHistoryCubit, TripHistoryState>(
      listenWhen: (a, b) => a.errorMessage != b.errorMessage,
      listener: (_, state) {
        final message = state.errorMessage;
        if (message != null) alertService.showErrorMessage(message);
      },
      child: AppScaffold(
        key: TripHistoryWidgetKeys.page,
        appBar: AppAppBar(title: l10n.kTripHistory, centerTitle: true),
        // No bottom gap: the list scrolls right down to the nav bar.
        padded: false,
        safeBottom: false,
        body: ValueListenableBuilder<TripHistoryTab>(
          valueListenable: _tab,
          builder: (context, tab, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacing.vGapMd,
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
                        loadingMore: state.loadingMore.contains(tab),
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
                        loadingMore: state.loadingMore.contains(tab),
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
          ).withPadding(AppSpacing.screen),
        ),
      ),
    );
  }
}

/// Trip cards, or [empty] when there are none; placeholder cards under a
/// skeleton while [loading], one more at the end while [loadingMore] (the next
/// page, fetched on scroll). Loaded or empty lists can be pulled to refresh
/// [tab] only, silently (shown trips stay until the new ones arrive).
class _TripList extends StatefulWidget {
  const _TripList({
    required this.trips,
    required this.empty,
    required this.loading,
    required this.loadingMore,
    required this.tab,
    required super.key,
  });

  final List<TripEntity> trips;
  final Widget empty;
  final bool loading;
  final bool loadingMore;

  /// The tab this list shows; pull to refresh reloads only this one.
  final TripHistoryTab tab;

  static final List<TripEntity> _placeholders = List.unmodifiable([
    for (var i = 0; i < AppConstants.skeletonItemCount; i++)
      TripEntity(
        id: '$i',
        vehicleType: AppStrings.emptyValue,
        durationMinutes: 0,
        distanceMiles: 0,
        fare: 0,
        currencyCode: AppConstants.currencyCode,
        pickupAddress: AppStrings.emptyValue,
        dropOffAddress: AppStrings.emptyValue,
        scheduledAt: DateTime.fromMillisecondsSinceEpoch(0),
        status: TripStatus.driverPending,
      ),
  ]);

  @override
  State<_TripList> createState() => _TripListState();
}

class _TripListState extends State<_TripList> with InfiniteScrollMixin {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<TripHistoryCubit>();
    attachScrollListener(
      scrollController: _scrollController,
      isLoading: () => cubit.state.loadingMore.contains(widget.tab),
      canFetchMore: () => cubit.state.hasMore.contains(widget.tab),
      onFetch: () => unawaited(cubit.loadMore(widget.tab)),
    );
  }

  @override
  void dispose() {
    detachScrollListener(_scrollController);
    _scrollController.dispose();
    super.dispose();
  }

  static Widget _placeholder(int i) =>
      TripCard(trip: _TripList._placeholders[i], onViewDetails: () {});

  @override
  Widget build(BuildContext context) {
    return SkeletonSwitcher(
      loading: widget.loading,
      skeleton: ListView.separated(
        padding: AppSpacing.vMd,
        itemCount: _TripList._placeholders.length,
        separatorBuilder: (_, _) => AppSpacing.vGapMd,
        itemBuilder: (_, i) => _placeholder(i),
      ).skeletonize(),
      child: _buildTrips(context),
    );
  }

  Widget _buildTrips(BuildContext context) {
    final trips = widget.trips;
    final Widget list = trips.isEmpty
        ? Padding(
            padding: EdgeInsets.only(bottom: context.bottomInset),
            child: widget.empty,
          )
        : ListView.separated(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            // The last card scrolls clear of the floating ride card.
            padding: AppSpacing.vMd.copyWith(
              bottom: AppSpacing.md + context.bottomInset,
            ),
            itemCount: trips.length + (widget.loadingMore ? 1 : 0),
            separatorBuilder: (_, _) => AppSpacing.vGapMd,
            itemBuilder: (context, i) => i == trips.length
                ? _placeholder(0).skeletonize()
                : EntranceAnimation(
                    delay: AppMotion.stagger(i % AppConstants.defaultPageSize),
                    child: TripCard(
                      key: TripHistoryWidgetKeys.tripCard(trips[i].id),
                      trip: trips[i],
                      onViewDetails: () => context.push(
                        TripDetailsScreen.routeName,
                        extra: trips[i],
                      ),
                    ),
                  ),
          );
    return list.withPullToRefresh(
      onRefresh: () => context.read<TripHistoryCubit>().refresh(widget.tab),
    );
  }
}
