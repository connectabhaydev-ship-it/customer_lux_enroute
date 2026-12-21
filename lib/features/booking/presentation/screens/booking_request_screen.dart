import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/validators/app_validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/hourly_settings.dart';
import '../args/booking_request_args.dart';
import '../args/choose_location_args.dart';
import '../args/choose_vehicle_args.dart';
import '../args/pickup_date_time_args.dart';
import '../bloc/booking_request_cubit.dart';
import '../bloc/booking_request_state.dart';
import '../bloc/hourly_settings_cubit.dart';
import '../bloc/hourly_settings_state.dart';
import 'choose_location_screen.dart';
import 'choose_vehicle_screen.dart';
import 'pickup_date_time_screen.dart';

/// "Where to?" booking form, opened from the Home drop-off field: full-bleed
/// map, Pickup / Drop Off ↔ Hourly switch on top, and the form in a sheet.
/// [args] may start it with a drop-off (Home's recent destinations).
class BookingRequestScreen extends StatelessWidget {
  const BookingRequestScreen({
    this.args = const BookingRequestArgs(),
    super.key,
  });

  final BookingRequestArgs args;

  static const String routeName = '/booking';

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = getIt<BookingRequestCubit>();
            unawaited(cubit.start(dropOff: args.dropOff));
            return cubit;
          },
        ),
        // Cached; fetched at once when uncached, else every few opens.
        BlocProvider(
          create: (_) {
            final cubit = getIt<HourlySettingsCubit>();
            unawaited(cubit.open());
            return cubit;
          },
        ),
      ],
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
  final _terminalController = TextEditingController();
  final _flightController = TextEditingController();
  final _flightFocus = FocusNode();

  /// The form in the sheet, validated by Continue.
  final _formKey = GlobalKey<FormState>();

  /// Sheet height (fraction of its space); the back button rides on top.
  final _sheetExtent = ValueNotifier<double>(AppSizes.draggableSheetInitial);

  /// The map, so the focus button above the sheet can move its camera.
  final _mapKey = GlobalKey<AppMapState>();

  /// Fields show the chosen places (empty until chosen).
  void _syncFields(BuildContext _, BookingRequestState state) {
    _pickupController.text = state.pickup?.label ?? '';
    _dropOffController.text = state.dropOff?.label ?? '';
  }

  @override
  void initState() {
    super.initState();
    // A drop-off given on open is set before the listener subscribes.
    _dropOffController.text =
        context.read<BookingRequestCubit>().state.dropOff?.label ?? '';
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropOffController.dispose();
    _terminalController.dispose();
    _flightController.dispose();
    _flightFocus.dispose();
    _sheetExtent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<BookingRequestCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<BookingRequestCubit, BookingRequestState>(
          listenWhen: (a, b) => a.pickup != b.pickup || a.dropOff != b.dropOff,
          listener: _syncFields,
        ),
        BlocListener<HourlySettingsCubit, HourlySettingsState>(
          listenWhen: (a, b) =>
              a.errorMessage != b.errorMessage && b.errorMessage != null,
          listener: (_, state) =>
              alertService.showErrorMessage(state.errorMessage!),
        ),
      ],
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // Map behind the status bar: dark icons, set here so a
        // previous screen's light style doesn't stick.
        value: AppSystemUi.dark,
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
                            // Floating back (left) and re-center (right) buttons
                            // over the map, just above the sheet (as on Choose
                            // on map); they slide out of view when the sheet
                            // opens fully. Re-center moves the camera back onto
                            // the route / pins without changing them.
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  AppCircleButton.back(
                                    key: BookingWidgetKeys.backButton,
                                    onTap: () => context.pop(),
                                  ),
                                  MapFocusButton.recenter(
                                    onTap: () => unawaited(
                                      _mapKey.currentState?.recenter(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppDraggableSheet(
                              // Continue stays in view on small screens.
                              openToContent: true,
                              onExtentChanged: (extent) =>
                                  _sheetExtent.value = extent,
                              child: _FormSheet(
                                pickupController: _pickupController,
                                dropOffController: _dropOffController,
                                terminalController: _terminalController,
                                flightController: _flightController,
                                flightFocus: _flightFocus,
                                formKey: _formKey,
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
      ),
    );
  }
}

/// Pickup and drop-off pins with the driving route, kept clear of the
/// switch on top and the sheet below.
class _RouteMap extends StatelessWidget {
  const _RouteMap({required this.mapKey});

  final GlobalKey<AppMapState> mapKey;

  /// The map's free strip: below the type switch, above the resting sheet.
  /// The sheet rests at a fraction of the space under the switch (not of the
  /// whole screen), so its height is measured from there; otherwise the
  /// camera fits a far smaller strip and the pins look too close together.
  static EdgeInsets _padding(BuildContext context, BoxConstraints constraints) {
    final top =
        MediaQuery.paddingOf(context).top +
        AppSpacing.screenWithVertical.vertical +
        AppSizes.minTouchTarget;
    return EdgeInsets.only(
      top: top,
      bottom: (constraints.maxHeight - top) * AppSizes.draggableSheetInitial,
    );
  }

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
              final pickup = state.pickup;
              final dropOff = state.type.isHourly ? null : state.dropOff;
              // Until both ends are chosen, the chosen place shows the
              // location pin (as on Home); then the ring, dot and route.
              final single = (pickup == null || dropOff == null)
                  ? (pickup ?? dropOff)
                  : null;
              final l10n = context.l10n;
              // The Appium key sits on a wrapper; the map keeps [mapKey].
              return KeyedSubtree(
                key: BookingWidgetKeys.map,
                child: AppMap(
                  key: mapKey,
                  // Its refit button sits above the sheet instead.
                  showRecenter: false,
                  initialTarget: context.read<BookingRequestCubit>().mapStart,
                  markers: [
                    if (single != null)
                      AppMapMarker(
                        point: single.point,
                        type: single == pickup
                            ? AppMapMarkerType.pickup
                            : AppMapMarkerType.dropOff,
                        label: single == pickup
                            ? l10n.kPickupCaption
                            : l10n.kDropOffCaption,
                        detail: single.label,
                      )
                    else if (pickup != null && dropOff != null) ...[
                      AppMapMarker(
                        point: pickup.point,
                        type: AppMapMarkerType.pickup,
                        label: l10n.kPickupCaption,
                        detail: pickup.label,
                      ),
                      AppMapMarker(
                        point: dropOff.point,
                        type: AppMapMarkerType.dropOff,
                        label: l10n.kDropOffCaption,
                        detail: dropOff.label,
                      ),
                    ],
                  ],
                  route: state.route.points,
                  padding: _padding(context, constraints),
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
    required this.pickupController,
    required this.dropOffController,
    required this.terminalController,
    required this.flightController,
    required this.flightFocus,
    required this.formKey,
  });

  final TextEditingController pickupController;
  final TextEditingController dropOffController;

  /// Airport pickup fields, owned by the screen.
  final TextEditingController terminalController;
  final TextEditingController flightController;
  final FocusNode flightFocus;

  /// Owned by the screen; validated by Continue.
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<BookingRequestCubit>();
    return BlocBuilder<BookingRequestCubit, BookingRequestState>(
      builder: (context, state) => Form(
        key: formKey,
        autovalidateMode: _autovalidate(state),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              state.type.isHourly ? l10n.kBookByTheHour : l10n.kWhereTo,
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
              readOnly: true,
              greyOutWhenLocked: false,
              validator: AppValidators.pickupLocation,
              onTap: () => _chooseLocation(context, LocationField.pickup),
            ),
            AppSpacing.vGapSmd,
            AppAnimatedSwitcher(
              child: state.type.isHourly
                  ? AppSelectField(
                      key: BookingWidgetKeys.hoursField,
                      hintText: l10n.kSelectHours,
                      value: _hoursLabel(context, state.bookedHours),
                      validator: AppValidators.bookingHours,
                      autovalidateMode: _autovalidate(state),
                      onTap: () => _pickHours(context),
                    )
                  : CustomFormField(
                      key: BookingWidgetKeys.dropOffField,
                      controller: dropOffController,
                      hintText: l10n.kEnterDropOffLocation,
                      readOnly: true,
                      greyOutWhenLocked: false,
                      validator: AppValidators.dropOffLocation,
                      onTap: () =>
                          _chooseLocation(context, LocationField.dropOff),
                    ),
            ),
            AppSpacing.vGapSmd,
            // Shared by both modes: a fresh field state per mode, so an error
            // from the other tab doesn't carry over.
            KeyedSubtree(
              key: ValueKey(state.type),
              child: AppSelectField(
                key: BookingWidgetKeys.dateTimeField,
                hintText: l10n.kSelectDateTime,
                value: state.scheduledAt == null
                    ? null
                    : context.pickupDateTime(state.scheduledAt!),
                validator: AppValidators.pickupTime,
                autovalidateMode: _autovalidate(state),
                onTap: () => _pickDateTime(context),
              ),
            ),
            // Hourly note sits after the last field, with the same gap
            // the fields use between each other.
            AnimatedSize(
              duration: AppMotion.normal,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: state.type.isHourly
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppSpacing.vGapSmd,
                        AppInfoBanner(
                          key: BookingWidgetKeys.hourlyChargeBanner,
                          title: l10n.kHourlyChargeTitle,
                          message: l10n.kHourlyChargeMessage,
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            AppSpacing.vGapMd,
            AppCheckbox(
              key: BookingWidgetKeys.boosterSeatCheckbox,
              value: state.boosterSeat,
              onChanged: cubit.setBoosterSeat,
              label: l10n.kIncludingKidsBoosterSeat,
            ),
            AppSpacing.vGapMd,
            AppCheckbox(
              key: BookingWidgetKeys.airportPickupCheckbox,
              value: state.airportPickup,
              onChanged: cubit.setAirportPickup,
              label: l10n.kIsAirportPickupLocation,
            ),
            AnimatedSize(
              duration: AppMotion.normal,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: state.airportPickup
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppSpacing.vGapMd,
                        CustomFormField(
                          key: BookingWidgetKeys.airportTerminalField,
                          controller: terminalController,
                          nextFocusNode: flightFocus,
                          hintText: l10n.kEnterTerminalNumber,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: const [UpperCaseFormatter()],
                          textInputAction: TextInputAction.next,
                          validator: AppValidators.airportTerminal,
                          onChanged: cubit.setAirportTerminal,
                        ),
                        AppSpacing.vGapSmd,
                        CustomFormField(
                          key: BookingWidgetKeys.flightNumberField,
                          controller: flightController,
                          focusNode: flightFocus,
                          hintText: l10n.kEnterFlightNumber,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: const [UpperCaseFormatter()],
                          textInputAction: TextInputAction.done,
                          validator: AppValidators.flightNumber,
                          onChanged: cubit.setFlightNumber,
                        ),
                        AppSpacing.vGapMd,
                        AppCheckbox(
                          key: BookingWidgetKeys.meetAndGreetCheckbox,
                          value: state.meetAndGreet,
                          onChanged: cubit.setMeetAndGreet,
                          label: l10n.kMeetAndGreetService,
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            AppSpacing.vGapLg,
            AppButton.primary(
              key: BookingWidgetKeys.continueButton,
              label: l10n.kContinue,
              onPressed: () => _chooseVehicle(context),
            ),
            AppSpacing.vGapLg,
          ],
        ).withPadding(AppSpacing.screen),
      ),
    );
  }

  /// Opens Choose your Ride once the form is complete; otherwise the
  /// fields show what's missing.
  void _chooseVehicle(BuildContext context) {
    final cubit = context.read<BookingRequestCubit>()..showErrors();
    if (!(formKey.currentState?.validate() ?? false)) return;
    final draft = cubit.state.toDraft();
    if (draft == null) return;
    context.unfocus();
    unawaited(
      context.push<void>(
        ChooseVehicleScreen.routeName,
        extra: ChooseVehicleArgs(draft: draft),
      ),
    );
  }

  /// After Continue, fields re-check as they change.
  static AutovalidateMode _autovalidate(BookingRequestState state) =>
      state.showErrors ? AutovalidateMode.always : AutovalidateMode.disabled;

  /// "3 hours", or null until hours are chosen.
  static String? _hoursLabel(BuildContext context, num? hours) {
    if (hours == null) return null;
    final settings = context.read<HourlySettingsCubit>().state.settings;
    return _hoursWithMiles(context, hours, settings);
  }

  /// "3 hours include 60 miles"; just "3 hours" when no miles are included.
  static String _hoursWithMiles(
    BuildContext context,
    num hours,
    HourlySettings? settings,
  ) {
    final l10n = context.l10n;
    final miles = settings?.includedMilesFor(hours) ?? 0;
    return miles > 0
        ? l10n.kHoursIncludeMiles(hours, miles)
        : l10n.kHoursOption(hours);
  }

  /// "Select Hours" sheet: the admin's hours (min → max by gap); keeps
  /// the choice. Without settings yet, fetches them again (a failure toasts).
  Future<void> _pickHours(BuildContext context) async {
    final cubit = context.read<BookingRequestCubit>();
    final settings = context.read<HourlySettingsCubit>();
    final hourly = settings.state.settings;
    if (hourly == null) return settings.fetch();
    final hours = await AppOptionSheet.show<num>(
      context,
      title: context.l10n.kSelectHours,
      selected: cubit.state.bookedHours,
      options: [
        for (final h in hourly.hourOptions)
          AppOption(
            value: h,
            label: _hoursWithMiles(context, h, hourly),
            key: BookingWidgetKeys.hoursOption(h),
          ),
      ],
    );
    if (hours != null && !cubit.isClosed) cubit.setBookedHours(hours);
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
