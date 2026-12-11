import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../booking/presentation/args/booking_request_args.dart';
import '../../../booking/presentation/screens/booking_request_screen.dart';
import '../../../booking/presentation/widgets/recent_destinations.dart';
import '../../domain/entities/saved_place_entity.dart';
import '../bloc/home_cubit.dart';
import '../bloc/home_state.dart';
import '../widgets/home_map.dart';

/// Home tab of the dashboard: greeting, map, "Where to?" field and saved places.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The dashboard keeps this tab alive, so the cubit outlives tab switches.
    return BlocProvider(
      create: (_) {
        final cubit = getIt<HomeCubit>();
        unawaited(cubit.locate());
        unawaited(cubit.loadRecent());
        return cubit;
      },
      child: AppScaffold(
        key: HomeWidgetKeys.page,
        padded: false,
        safeBottom: false,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The greeting stays pinned; only the content below it scrolls.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.none,
              ),
              child: BlocSelector<HomeCubit, HomeState, String>(
                selector: (state) => state.firstName,
                builder: (context, firstName) => _Header(firstName: firstName),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.lg,
                  AppSpacing.screenHorizontal,
                  AppSpacing.md + context.bottomInset,
                ),
                child: BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeMap(
                        key: HomeWidgetKeys.map,
                        location: state.location,
                        address: state.address?.label,
                        onFocus: context.read<HomeCubit>().focus,
                      ),
                      AppSpacing.vGapLg,
                      Text(
                        l10n.kWhereTo,
                        key: HomeWidgetKeys.whereToText,
                        style: context.text.headlineLarge,
                      ),
                      AppSpacing.vGapSm,
                      AnimatedHintField(
                        key: HomeWidgetKeys.dropOffField,
                        readOnly: true,
                        hints: [
                          l10n.kEnterDropOffLocation,
                          l10n.kDropOffHintAirport,
                          l10n.kDropOffHintHotel,
                          l10n.kDropOffHintMeeting,
                          l10n.kDropOffHintDinner,
                        ],
                        onTap: () =>
                            context.push(BookingRequestScreen.routeName),
                      ),
                      for (final place in state.savedPlaces) ...[
                        AppSpacing.vGapSmd,
                        _SavedPlaceTile(place: place),
                      ],
                      if (state.recent.isNotEmpty) AppSpacing.vGapLg,
                      RecentDestinations(
                        places: state.recent,
                        titleKey: HomeWidgetKeys.recentDestinationsText,
                        tileKey: (place) =>
                            HomeWidgetKeys.recentDestinationTile(
                              place.placeId ?? place.label,
                            ),
                        onTap: (place) => context.push(
                          BookingRequestScreen.routeName,
                          extra: BookingRequestArgs(dropOff: place),
                        ),
                        onLongPress: (place) {
                          final cubit = context.read<HomeCubit>();
                          confirmRemoveRecentDestination(
                            context,
                            onRemove: () => cubit.removeRecent(place),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Good Morning, Alex" and the notifications bell.
class _Header extends StatelessWidget {
  const _Header({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final greeting = GreetingPeriod.of(DateTime.now()).greeting(l10n);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          // Types in once: the tab stays alive, so it plays when the
          // dashboard opens, not on every tab switch.
          child: TypewriterText(
            firstName.isEmpty
                ? greeting
                : l10n.kGreetingWithName(greeting, firstName),
            key: HomeWidgetKeys.greetingText,
            style: context.text.headlineLarge,
          ),
        ),
        // TODO(notifications): bell hidden until the Notifications screen
        // exists. Restore it (key HomeWidgetKeys.notificationsButton) and
        // re-add it to home_widget_keys_test.dart:
        // AppSpacing.hGapMd,
        // AppCircleButton(
        //   key: HomeWidgetKeys.notificationsButton,
        //   icon: UniversalImage(path: Assets.svgs.bell.path),
        //   semanticLabel: l10n.kNotifications,
        //   onTap: () {},
        // ),
      ],
    );
  }
}

class _SavedPlaceTile extends StatelessWidget {
  const _SavedPlaceTile({required this.place});

  final SavedPlaceEntity place;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      key: HomeWidgetKeys.savedPlaceTile(place.id),
      leading: UniversalImage(path: Assets.svgs.locationPin.path),
      leadingSize: AppSizes.iconSm,
      title: place.name,
      subtitle: place.address,
      minHeight: AppSizes.listTileHeightLg,
      pressedScale: PressableContainer.noScale,
      // TODO(places): push BookingRequestScreen with
      // BookingRequestArgs(dropOff: …) once the places API gives coordinates.
      onTap: () {},
    );
  }
}
