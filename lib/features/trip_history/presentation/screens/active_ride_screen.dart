import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/url_launcher_utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../booking/domain/entities/driver_location_fix.dart';
import '../../../chat/presentation/args/chat_args.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../rating/presentation/screens/rate_driver_screen.dart';
import '../../domain/entities/trip_driver.dart';
import '../../domain/entities/trip_entity.dart';
import '../bloc/driver_location_cubit.dart';
import '../bloc/trip_details_cubit.dart';
import '../bloc/trip_route_cubit.dart';
import '../bloc/trip_route_state.dart';
import '../widgets/trip_route_map.dart';
import 'cancel_trip_screen.dart';
import 'trip_history_screen.dart';

/// Active Ride: full-bleed map (route, pins and the driver's live position)
/// with the trip in a sheet: status, driver (call), booking ID, booked on,
/// pickup time, route and "Cancel" until the trip starts; once completed,
/// "Rate your driver" (until rated or skipped). Only the driver moves the
/// ride on, so there is no step button. [trip] is kept live by the
/// route's `TripScope` (pushes and the booking topic); the driver's position
/// comes from their location topic ([DriverLocationCubit]). The route shows
/// the current leg (the driver's way to the pickup, then the ride) and
/// shrinks as the car moves ([TripRouteCubit.track]).
class ActiveRideScreen extends StatefulWidget {
  const ActiveRideScreen({required this.trip, super.key});

  final TripEntity trip;

  static const String path = 'active';
  static const String routeName = '${TripHistoryScreen.routeName}/$path';

  @override
  State<ActiveRideScreen> createState() => _ActiveRideScreenState();
}

class _ActiveRideScreenState extends State<ActiveRideScreen> {
  /// Sheet height (fraction of its space); the buttons ride on top.
  final _sheetExtent = ValueNotifier<double>(AppSizes.draggableSheetInitial);

  /// The map, so the button above the sheet can move its camera.
  final _mapKey = GlobalKey<AppMapState>();

  /// The driver's live position, following the trip's current driver.
  late final DriverLocationCubit _driverLocation = getIt<DriverLocationCubit>()
    ..follow(_liveDriverId(widget.trip), bookingId: widget.trip.id);

  /// The trip's route (cached per trip), cut back as the car moves.
  late final TripRouteCubit _route = getIt<TripRouteCubit>(
    param1: widget.trip.id,
  );

  @override
  void initState() {
    super.initState();
    // MQTT down: fetch the trip every few seconds while the driver comes.
    context.read<TripDetailsCubit>().pollWhileOffline();
    _track();
  }

  @override
  void didUpdateWidget(ActiveRideScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _driverLocation.follow(
      _liveDriverId(widget.trip),
      bookingId: widget.trip.id,
    );
    _track();
  }

  @override
  void dispose() {
    _sheetExtent.dispose();
    unawaited(_driverLocation.close());
    unawaited(_route.close());
    super.dispose();
  }

  /// Picks the route leg and cuts off what the car has travelled: on a trip
  /// change and on each accepted fix (not per animation frame).
  void _track() => unawaited(
    _route.track(
      widget.trip,
      driverPosition(_driverLocation.state, widget.trip),
    ),
  );

  /// The driver to follow: only while one is on the ride.
  static String? _liveDriverId(TripEntity trip) =>
      trip.status.isLive ? trip.driver?.id : null;

  /// Onto the driver when their position is known, else the route.
  void _focus() {
    final map = _mapKey.currentState;
    final driverAt = driverPosition(_driverLocation.state, widget.trip);
    unawaited(
      driverAt == null ? map?.recenter() : map?.focusOn(() async => driverAt),
    );
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _driverLocation),
      BlocProvider.value(value: _route),
    ],
    child: BlocListener<DriverLocationCubit, DriverLocationFix?>(
      listener: (_, _) => _track(),
      child: Scaffold(
        key: TripHistoryWidgetKeys.activePage,
        body: Stack(
          children: [
            Positioned.fill(
              child: _ActiveRideMap(trip: widget.trip, mapKey: _mapKey),
            ),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  children: [
                    // Back (left) and re-center (right) over the map, just above
                    // the sheet; they slide away when it opens fully.
                    ValueListenableBuilder<double>(
                      valueListenable: _sheetExtent,
                      builder: (context, extent, child) => Positioned(
                        left: AppSpacing.screenHorizontal,
                        right: AppSpacing.screenHorizontal,
                        bottom: constraints.maxHeight * extent + AppSpacing.lg,
                        child: child!,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppCircleButton.back(
                            key: TripHistoryWidgetKeys.activeBackButton,
                            onTap: () => context.pop(),
                          ),
                          MapFocusButton.recenter(
                            key: TripHistoryWidgetKeys.activeRecenterButton,
                            onTap: _focus,
                          ),
                        ],
                      ),
                    ),
                    AppDraggableSheet(
                      onExtentChanged: (extent) => _sheetExtent.value = extent,
                      child: _TripSheet(trip: widget.trip),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The driver's live position, else the last one the trip was loaded with.
GeoPoint? driverPosition(DriverLocationFix? fix, TripEntity trip) =>
    fix?.point ?? trip.driver?.currentLocation;

/// The route with its pins and the driver's live position, kept clear of
/// the resting sheet. Shows only the route still ahead of the car: before
/// the pickup its way there plus the ride to the drop-off, then what is
/// left of the ride ([TripRouteState.ahead]).
// TODO(ride-tracking): "Updated 2 min ago" when the last fix's `recordedAt`
// is over 30 s old (`appState` background explains the gap); no design yet.
class _ActiveRideMap extends StatelessWidget {
  const _ActiveRideMap({required this.trip, required this.mapKey});

  final TripEntity trip;
  final GlobalKey<AppMapState> mapKey;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final top = MediaQuery.paddingOf(context).top;
      final padding = EdgeInsets.only(
        top: top,
        bottom: (constraints.maxHeight - top) * AppSizes.draggableSheetInitial,
      );
      return BlocSelector<
        TripRouteCubit,
        TripRouteState,
        (List<GeoPoint>, List<GeoPoint>)
      >(
        selector: (state) => state.ahead,
        builder: (context, ahead) {
          // Joined once per route change, not per driver fix.
          final route = TripRouteState.joined(ahead);
          return BlocBuilder<DriverLocationCubit, DriverLocationFix?>(
            builder: (context, fix) {
              final driverAt = driverPosition(fix, trip);
              return KeyedSubtree(
                key: TripHistoryWidgetKeys.activeMap,
                child: AppMap(
                  key: mapKey,
                  initialTarget: driverAt ?? trip.pickupPoint,
                  markers: [
                    ...tripMarkers(context, trip),
                    if (driverAt != null)
                      AppMapMarker(
                        point: driverAt,
                        type: AppMapMarkerType.driver,
                        // Null keeps the last heading shown.
                        rotation: fix?.heading,
                        motion: fix == null || fix.isStopped
                            ? AppMapMarkerMotion.settle
                            : AppMapMarkerMotion.follow,
                      ),
                  ],
                  route: route,
                  padding: padding,
                ),
              );
            },
          );
        },
      );
    },
  );
}

/// The trip in the sheet: status, driver, booking details, route and
/// Cancel.
class _TripSheet extends StatelessWidget {
  const _TripSheet({required this.trip});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: AppSpacing.screen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSpacing.vGapLg,
          Text(
            trip.status.label(l10n),
            key: TripHistoryWidgetKeys.activeTitleText,
            style: context.text.headlineLarge,
          ),
          if (trip.canRateDriver) ...[
            AppSpacing.vGapMd,
            AppButton.primary(
              key: TripHistoryWidgetKeys.activeRateButton,
              label: l10n.kRateDriver,
              onPressed: () =>
                  context.push(RateDriverScreen.routeName, extra: trip),
            ),
          ],
          if (trip.driver case final driver?) ...[
            AppSpacing.vGapMd,
            _DriverHeader(driver: driver),
          ],
          AppSpacing.vGapMd,
          _BookingDetails(trip: trip),
          AppSpacing.vGapMd,
          RouteCard(
            key: TripHistoryWidgetKeys.activeRouteBox,
            pickup: trip.pickupAddress,
            dropOff: trip.dropOffAddress.isEmpty ? null : trip.dropOffAddress,
          ),
          if (trip.status.canCancel) ...[
            AppSpacing.vGapLg,
            Center(
              child: AppTextLink(
                key: TripHistoryWidgetKeys.activeCancelLink,
                text: l10n.kCancel,
                onTap: () =>
                    context.push(CancelTripScreen.routeName, extra: trip),
              ),
            ),
          ],
          AppSpacing.vGapLg,
        ],
      ),
    );
  }
}

/// The driver: photo, name, vehicle and plate, rating, and chat and call
/// buttons.
class _DriverHeader extends StatelessWidget {
  const _DriverHeader({required this.driver});

  final TripDriver driver;

  Future<void> _call(BuildContext context, String mobile) async {
    final message = context.l10n.kCouldNotCall;
    if (!await UrlLauncherUtils.open('tel:$mobile')) {
      alertService.showErrorMessage(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = [
      ?driver.vehicleMakerType,
      ?driver.plate,
    ].join(' ${AppStrings.dotSeparator} ');
    return AppPersonHeader(
      key: TripHistoryWidgetKeys.activeDriverHeader,
      name: driver.fullName,
      imageUrl: driver.profilePicUrl,
      rating: driver.avgRating,
      details: vehicle,
      actions: [
        if (driver.id case final driverId?)
          AppCircleButton(
            key: TripHistoryWidgetKeys.activeChatButton,
            icon: UniversalImage(path: Assets.svgs.message.path),
            semanticLabel: context.l10n.kChatWithDriver,
            onTap: () => context.push(
              ChatScreen.routeName,
              extra: ChatArgs(
                peerId: driverId,
                name: driver.fullName,
                subtitle: vehicle.isEmpty ? null : vehicle,
                imageUrl: driver.profilePicUrl,
              ),
            ),
          ),
        if (driver.mobile case final mobile? when mobile.isNotEmpty)
          AppCircleButton(
            key: TripHistoryWidgetKeys.activeCallButton,
            icon: UniversalImage(path: Assets.svgs.call.path),
            semanticLabel: context.l10n.kCallDriver,
            onTap: () => unawaited(_call(context, mobile)),
          ),
      ],
    );
  }
}

/// Booking ID and booked-on side by side, then the pickup time.
class _BookingDetails extends StatelessWidget {
  const _BookingDetails({required this.trip});

  final TripEntity trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ticketId = trip.ticketId;
    final bookedAt = trip.createdAt;
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _LabeledValue(
                  key: TripHistoryWidgetKeys.activeBookingIdText,
                  label: l10n.kBookingId,
                  value: ticketId ?? AppStrings.emptyValue,
                ),
              ),
              AppSpacing.hGapMd,
              Expanded(
                child: _LabeledValue(
                  key: TripHistoryWidgetKeys.activeBookedOnText,
                  label: l10n.kBookedOn,
                  value: bookedAt == null
                      ? AppStrings.emptyValue
                      : context.pickupDateTime(bookedAt),
                  end: true,
                ),
              ),
            ],
          ),
          AppSpacing.vGapSmd,
          AppDetailRow(
            key: TripHistoryWidgetKeys.activePickupTimeRow,
            label: l10n.kPickupTime,
            value: context.pickupDateTime(trip.scheduledAt),
          ),
        ],
      ),
    );
  }
}

/// A small gray label over its value (Booking ID / Booked On).
class _LabeledValue extends StatelessWidget {
  const _LabeledValue({
    required this.label,
    required this.value,
    this.end = false,
    super.key,
  });

  final String label;
  final String value;

  /// Aligned to the end edge (the right column).
  final bool end;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.vGapXs,
        Text(
          value,
          style: text.titleSmall,
          textAlign: end ? TextAlign.end : TextAlign.start,
        ),
      ],
    );
  }
}
