import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../args/choose_location_args.dart';
import '../args/choose_vehicle_args.dart';
import '../args/pickup_date_time_args.dart';
import '../bloc/booking_request_cubit.dart';
import '../bloc/booking_request_state.dart';
import 'choose_location_screen.dart';
import 'choose_vehicle_screen.dart';
import 'pickup_date_time_screen.dart';

/// "Where to?" booking form, opened from the Home drop-off field: full-bleed
/// map, Pickup / Drop Off ↔ Hourly switch on top, and the form in a sheet.
class BookingRequestScreen extends StatelessWidget {
  const BookingRequestScreen({super.key});

  static const String routeName = '/booking';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BookingRequestCubit>()..locatePickup(),
      child: const _BookingRequestView(),
    );
  }
}

class _BookingRequestView extends StatefulWidget {
  const _BookingRequestView();

  @override
  State<_BookingRequestView> createState() => _BookingRequestViewState();
}

class _BookingRequestViewState extends State<_BookingRequestView> {
  final _pickupController = TextEditingController();
  final _dropOffController = TextEditingController();

  /// Sheet height (fraction of its space); the back button rides on top.
  final _sheetExtent = ValueNotifier<double>(AppSizes.draggableSheetInitial);

  /// The map, so the focus button above the sheet can move its camera.
  final _mapKey = GlobalKey<AppMapState>();

  /// Fields show the chosen places; "Current Location" until the pickup's
  /// address is known.
  void _syncFields(BuildContext context, BookingRequestState state) {
    final pickup = state.pickup;
    _pickupController.text = pickup == null
        ? ''
        : (pickup.label.isEmpty ? context.l10n.kCurrentLocation : pickup.label);
    _dropOffController.text = state.dropOff?.label ?? '';
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropOffController.dispose();
    _sheetExtent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<BookingRequestCubit>();
    return BlocListener<BookingRequestCubit, BookingRequestState>(
      listenWhen: (a, b) => a.pickup != b.pickup || a.dropOff != b.dropOff,
      listener: _syncFields,
      child: Scaffold(
        key: BookingWidgetKeys.page,
        body: Stack(
          children: [
            // Display only: the route with its pins (places are chosen on
            // Choose Locations).
            Positioned.fill(child: _RouteMap(mapKey: _mapKey)),
            SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: AppSpacing.screenWithVertical,
                    child:
                        BlocSelector<
                          BookingRequestCubit,
                          BookingRequestState,
                          BookingType
                        >(
                          selector: (state) => state.type,
                          builder: (context, type) =>
                              AppSegmentedControl<BookingType>(
                                key: BookingWidgetKeys.typeControl,
                                selected: type,
                                onChanged: cubit.setType,
                                segments: [
                                  for (final option in BookingType.values)
                                    AppSegment(
                                      value: option,
                                      label: option.label(l10n),
                                      id: option.name,
                                    ),
                                ],
                              ),
                        ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => Stack(
                        children: [
                          // Floating back (left) and focus (right) buttons
                          // over the map, just above the sheet (as on Choose
                          // on map); they slide out of view when the sheet
                          // opens fully.
                          ValueListenableBuilder<double>(
                            valueListenable: _sheetExtent,
                            builder: (context, extent, child) => Positioned(
                              left: AppSpacing.screenHorizontal,
                              right: AppSpacing.screenHorizontal,
                              bottom:
                                  constraints.maxHeight * extent +
                                  AppSpacing.lg,
                              child: child!,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppCircleButton.back(
                                  key: BookingWidgetKeys.backButton,
                                  onTap: () => context.pop(),
                                ),
                                MapFocusButton(
                                  onTap: () => unawaited(
                                    _mapKey.currentState?.focusOn(
                                      context
                                          .read<BookingRequestCubit>()
                                          .myLocation,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Drag the sheet down to see the map, up to open
                          // it fully; it snaps to the design height in
                          // between.
                          NotificationListener<DraggableScrollableNotification>(
                            onNotification: (notification) {
                              _sheetExtent.value = notification.extent;
                              return false;
                            },
                            child: DraggableScrollableSheet(
                              initialChildSize: AppSizes.draggableSheetInitial,
                              minChildSize: AppSizes.draggableSheetMin,
                              maxChildSize: AppSizes.draggableSheetMax,
                              snap: true,
                              snapSizes: const [AppSizes.draggableSheetInitial],
                              builder: (context, scrollController) =>
                                  _FormSheet(
                                    scrollController: scrollController,
                                    pickupController: _pickupController,
                                    dropOffController: _dropOffController,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pickup and drop-off pins with the driving route, kept clear of the
/// switch on top and the sheet below.
class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.mapKey});

  final GlobalKey<AppMapState> mapKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          BlocBuilder<BookingRequestCubit, BookingRequestState>(
            buildWhen: (a, b) =>
                a.pickup != b.pickup ||
                a.dropOff != b.dropOff ||
                a.route != b.route ||
                a.type != b.type,
            builder: (context, state) {
              final (pickup, dropOff) = (state.pickup, state.dropOff);
              // The Appium key sits on a wrapper; the map keeps [mapKey].
              return KeyedSubtree(
                key: BookingWidgetKeys.map,
                child: AppMap(
                  key: mapKey,
                  initialTarget: pickup?.point,
                  markers: [
                    if (pickup != null)
                      AppMapMarker(
                        point: pickup.point,
                        type: AppMapMarkerType.pickup,
                      ),
                    if (dropOff != null && !state.type.isHourly)
                      AppMapMarker(
                        point: dropOff.point,
                        type: AppMapMarkerType.dropOff,
                      ),
                  ],
                  route: state.route,
                  padding: EdgeInsets.only(
                    top:
                        MediaQuery.paddingOf(context).top +
                        AppSizes.buttonHeightLg +
                        AppSpacing.lg,
                    bottom:
                        constraints.maxHeight * AppSizes.draggableSheetInitial,
                  ),
                ),
              );
            },
          ),
    );
  }
}

/// White sheet with the drag handle, "Where to?" and the form.
class _FormSheet extends StatelessWidget {
  const _FormSheet({
    required this.scrollController,
    required this.pickupController,
    required this.dropOffController,
  });

  /// From [DraggableScrollableSheet]: scrolling drags the sheet first.
  final ScrollController scrollController;
  final TextEditingController pickupController;
  final TextEditingController dropOffController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<BookingRequestCubit>();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          controller: scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: BlocBuilder<BookingRequestCubit, BookingRequestState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSpacing.vGapSmd,
                const AppSheetHandle(),
                AppSpacing.vGapLg,
                Text(
                  l10n.kWhereTo,
                  key: BookingWidgetKeys.whereToText,
                  style: context.text.headlineLarge,
                ),
                AppSpacing.vGapMd,
                CustomFormField(
                  key: BookingWidgetKeys.pickupField,
                  controller: pickupController,
                  hintText: state.locatingPickup
                      ? l10n.kFetchingLocation
                      : l10n.kEnterPickupLocation,
                  contentPadding: AppSpacing.inputLg,
                  readOnly: true,
                  greyOutWhenLocked: false,
                  onTap: () => _chooseLocation(context, LocationField.pickup),
                ),
                AppSpacing.vGapSmd,
                AppAnimatedSwitcher(
                  child: state.type.isHourly
                      ? AppSelectField(
                          key: BookingWidgetKeys.hoursField,
                          hintText: l10n.kSelectHours,
                          contentPadding: AppSpacing.inputLg,
                          // TODO(booking): hours picker.
                          onTap: () {},
                        )
                      : CustomFormField(
                          key: BookingWidgetKeys.dropOffField,
                          controller: dropOffController,
                          hintText: l10n.kEnterDropOffLocation,
                          contentPadding: AppSpacing.inputLg,
                          readOnly: true,
                          greyOutWhenLocked: false,
                          onTap: () =>
                              _chooseLocation(context, LocationField.dropOff),
                        ),
                ),
                AppSpacing.vGapSmd,
                AppSelectField(
                  key: BookingWidgetKeys.dateTimeField,
                  hintText: l10n.kSelectDateTime,
                  value: state.scheduledAt == null
                      ? null
                      : context.pickupDateTime(state.scheduledAt!),
                  contentPadding: AppSpacing.inputLg,
                  onTap: () => _pickDateTime(context),
                ),
                AppSpacing.vGapMd,
                AppCheckbox(
                  key: BookingWidgetKeys.boosterSeatCheckbox,
                  value: state.boosterSeat,
                  onChanged: cubit.setBoosterSeat,
                  label: l10n.kIncludingKidsBoosterSeat,
                ),
                AppCheckbox(
                  key: BookingWidgetKeys.airportPickupCheckbox,
                  value: state.airportPickup,
                  onChanged: cubit.setAirportPickup,
                  label: l10n.kIsAirportPickupLocation,
                ),
                AppSpacing.vGapLg,
                AppButton.primary(
                  key: BookingWidgetKeys.continueButton,
                  label: l10n.kContinue,
                  onPressed: () => _chooseVehicle(context),
                ),
                AppSpacing.vGapMd,
              ],
            ).withPadding(AppSpacing.screen),
          ),
        ),
      ),
    );
  }

  /// Opens Choose your Ride for the chosen places.
  // TODO(booking): require the full form (hours, date & time) before
  // continuing.
  void _chooseVehicle(BuildContext context) {
    final state = context.read<BookingRequestCubit>().state;
    final pickup = state.pickup;
    if (pickup == null) return;
    unawaited(
      context.push<void>(
        ChooseVehicleScreen.routeName,
        extra: ChooseVehicleArgs(
          pickup: pickup,
          dropOff: state.type.isHourly ? null : state.dropOff,
          scheduledAt: state.scheduledAt,
        ),
      ),
    );
  }

  /// Opens Pickup date; keeps the chosen date and time.
  Future<void> _pickDateTime(BuildContext context) async {
    final cubit = context.read<BookingRequestCubit>();
    final at = await context.push<DateTime>(
      PickupDateTimeScreen.routeName,
      extra: PickupDateTimeArgs(initial: cubit.state.scheduledAt),
    );
    if (at != null && !cubit.isClosed) cubit.setScheduledAt(at);
  }

  /// Opens Choose Locations on [field]; fills both fields from the result.
  Future<void> _chooseLocation(
    BuildContext context,
    LocationField field,
  ) async {
    final cubit = context.read<BookingRequestCubit>();
    final result = await context.push<ChosenLocations>(
      ChooseLocationScreen.routeName,
      extra: ChooseLocationArgs(
        focus: field,
        pickup: cubit.state.pickup,
        dropOff: cubit.state.dropOff,
        withDropOff: !cubit.state.type.isHourly,
      ),
    );
    if (result == null) return;
    await cubit.setLocations(result.pickup, result.dropOff);
  }
}
