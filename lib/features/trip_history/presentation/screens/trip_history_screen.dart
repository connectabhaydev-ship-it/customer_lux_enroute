import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/trip_entity.dart';
import '../bloc/trip_history_cubit.dart';
import '../bloc/trip_history_state.dart';
import '../widgets/trip_card.dart';

/// The Upcoming / Past switch of [TripHistoryScreen].
enum TripHistoryTab { upcoming, past }

/// Trip History tab of the dashboard: Upcoming / Past switch and trip cards,
/// or an empty state when a list has no trips.
class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  static const String routeName = '/trip-history';

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  // Visual-only: nothing else reads the selected tab.
  final _tab = ValueNotifier(TripHistoryTab.upcoming);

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
      create: (_) => getIt<TripHistoryCubit>(),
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
                  AppSegment(
                    value: TripHistoryTab.upcoming,
                    label: l10n.kUpcoming,
                    id: TripHistoryTab.upcoming.name,
                  ),
                  AppSegment(
                    value: TripHistoryTab.past,
                    label: l10n.kPast,
                    id: TripHistoryTab.past.name,
                  ),
                ],
              ),
              Expanded(
                child: BlocBuilder<TripHistoryCubit, TripHistoryState>(
                  builder: (context, state) => AppAnimatedSwitcher(
                    child: switch (tab) {
                      TripHistoryTab.upcoming => _TripList(
                        key: TripHistoryWidgetKeys.upcomingList,
                        trips: state.upcoming,
                        empty: AppEmptyState(
                          key: TripHistoryWidgetKeys.upcomingEmptyState,
                          image: UniversalImage(
                            path: Assets.images.noHistory.path,
                          ),
                          title: l10n.kNoUpcomingRides,
                          message: l10n.kNoUpcomingRidesMessage,
                        ),
                      ),
                      TripHistoryTab.past => _TripList(
                        key: TripHistoryWidgetKeys.pastList,
                        trips: state.past,
                        empty: AppEmptyState(
                          key: TripHistoryWidgetKeys.pastEmptyState,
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
    );
  }
}

/// Trip cards, or [empty] when there are none.
class _TripList extends StatelessWidget {
  const _TripList({
    required this.trips,
    required this.empty,
    required super.key,
  });

  final List<TripEntity> trips;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) return empty;
    return ListView.separated(
      padding: AppSpacing.vMd,
      itemCount: trips.length,
      separatorBuilder: (_, _) => AppSpacing.vGapMd,
      itemBuilder: (context, i) => EntranceAnimation(
        delay: AppMotion.stagger(i),
        child: TripCard(
          key: TripHistoryWidgetKeys.tripCard(trips[i].id),
          trip: trips[i],
          // TODO(trips): open the trip details screen once it's built.
          onViewDetails: null,
        ),
      ),
    );
  }
}
