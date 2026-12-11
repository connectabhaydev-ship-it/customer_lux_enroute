import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../trip_history/domain/entities/trip_entity.dart';
import '../../../trip_history/presentation/bloc/trip_history_cubit.dart';
import '../../../trip_history/presentation/bloc/trip_history_state.dart';
import '../../../trip_history/presentation/screens/active_ride_screen.dart';
import '../../../trip_history/presentation/widgets/trip_status_label.dart';

/// Card floating over every dashboard tab while a ride is under way
/// ([TripHistoryState.underway]: driver on the way, arrived or on trip); a tap opens Active Ride. Several rides form
/// a carousel. Takes no space when there is none.
class OnTripCards extends StatelessWidget {
  const OnTripCards({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TripHistoryCubit, TripHistoryState>(
        buildWhen: (a, b) => !listEquals(a.underway, b.underway),
        builder: (context, state) {
          final trips = state.underway;
          if (trips.isEmpty) return const SizedBox.shrink();
          return EntranceAnimation(
            child: trips.length == 1
                ? _OnTripCard(trip: trips.single).withCardGaps(last: true)
                // A ride added or finished starts the carousel afresh.
                : _OnTripCarousel(
                    key: ValueKey(trips.map((t) => t.id).join(',')),
                    trips: trips,
                  ),
          );
        },
      );
}

extension on Widget {
  /// Space around a card, inside the carousel page so its shadow isn't cut.
  /// Only the [last] (single) card has an end gap: in the carousel the next
  /// card's start gap separates the two.
  Widget withCardGaps({bool last = false}) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: AppSpacing.screenHorizontal,
      end: last ? AppSpacing.screenHorizontal : AppSpacing.none,
      top: AppSpacing.sm,
      bottom: AppSpacing.md,
    ),
    child: this,
  );
}

/// One page per ride: the next card peeks in at the end, it loops, and it
/// moves on every [AppMotion.carouselInterval] unless it is being touched,
/// is covered by another screen, or the user asked for less motion.
class _OnTripCarousel extends StatefulWidget {
  const _OnTripCarousel({required this.trips, super.key});

  final List<TripEntity> trips;

  @override
  State<_OnTripCarousel> createState() => _OnTripCarouselState();
}

class _OnTripCarouselState extends State<_OnTripCarousel> {
  /// Loops before the first page, so it can be swiped back too.
  static const _loopStart = 50;

  late final _controller = PageController(
    viewportFraction: AppSizes.carouselPageFraction,
    initialPage: _loopStart * _count,
  );
  Timer? _autoSlide;
  bool _canAutoSlide = false;

  int get _count => widget.trips.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _canAutoSlide =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    _restartAutoSlide();
  }

  @override
  void dispose() {
    _autoSlide?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartAutoSlide() {
    _autoSlide?.cancel();
    if (!_canAutoSlide) return;
    _autoSlide = Timer.periodic(AppMotion.carouselInterval, (_) {
      if (!_controller.hasClients) return;
      unawaited(
        _controller.nextPage(
          duration: AppMotion.slow,
          curve: AppMotion.standard,
        ),
      );
    });
  }

  /// No auto slide from the start of a drag until it has settled; then the
  /// wait starts over.
  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _autoSlide?.cancel();
    } else if (notification is ScrollEndNotification) {
      _restartAutoSlide();
      WidgetsBinding.instance.addPostFrameCallback((_) => _recentre());
    }
    return false;
  }

  /// Back to the same ride's page near [_loopStart], so swiping back never
  /// reaches the first page. The card shown doesn't change.
  void _recentre() {
    if (!mounted || !_controller.hasClients) return;
    if (_controller.position.isScrollingNotifier.value) return;
    final page = _controller.page?.round();
    if (page == null) return;
    final target = _loopStart * _count + page % _count;
    if (page != target) _controller.jumpToPage(target);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // A PageView can't size itself: invisible copies of the cards give the
      // carousel the height of the tallest one.
      for (final trip in widget.trips)
        Visibility.maintain(
          visible: false,
          child: FractionallySizedBox(
            widthFactor: AppSizes.carouselPageFraction,
            child: _OnTripCard(trip: trip, keyed: false).withCardGaps(),
          ),
        ),
      Positioned.fill(
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: PageView.builder(
            key: DashboardWidgetKeys.onTripCarousel,
            controller: _controller,
            padEnds: false,
            itemBuilder: (_, page) => Align(
              alignment: Alignment.bottomCenter,
              child: _OnTripCard(trip: widget.trips[page % _count])
                  .withCardGaps(),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Status, booking type, addresses (pickup only when hourly) and vehicle of a
/// ride under way.
// TODO(design): placeholder look until the card is designed.
class _OnTripCard extends StatelessWidget {
  const _OnTripCard({required this.trip, this.keyed = true});

  final TripEntity trip;

  /// Off for the carousel's invisible sizing copies.
  final bool keyed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final l10n = context.l10n;
    final hours = trip.bookedHours;
    return PressableContainer(
      key: keyed ? DashboardWidgetKeys.onTripCard(trip.id) : null,
      onTap: () => context.push(ActiveRideScreen.routeName, extra: trip),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.tripCard,
          boxShadow: AppElevation.shadows(AppElevation.level3, colors.shadow),
        ),
        child: AppSectionCard(
          color: colors.surface,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The type drops below the status when both don't fit.
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        TripStatusLabel(status: trip.status),
                        AppToneBadge(
                          key: keyed
                              ? DashboardWidgetKeys.onTripBookingType(trip.id)
                              : null,
                          label: hours != null
                              ? l10n.kHourlyRideHours(hours)
                              : BookingType.pointToPoint.label(l10n),
                          tone: AppTone.neutral,
                        ),
                      ],
                    ),
                    AppSpacing.vGapSm,
                    RouteStops(
                      key: keyed
                          ? DashboardWidgetKeys.onTripRoute(trip.id)
                          : null,
                      addressMaxLines: 1,
                      stops: [
                        RouteStop(
                          caption: l10n.kPickupCaption,
                          address: trip.pickupAddress,
                        ),
                        if (!trip.isHourly && trip.dropOffAddress.isNotEmpty)
                          RouteStop(
                            caption: l10n.kDropOffCaption,
                            address: trip.dropOffAddress,
                          ),
                      ],
                    ),
                    AppSpacing.vGapSm,
                    Text(
                      trip.vehicleType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(color: colors.outline),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGapSm,
              UniversalImage(
                path: Assets.svgs.arrowRight.path,
                height: AppSizes.iconXs,
                color: colors.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
