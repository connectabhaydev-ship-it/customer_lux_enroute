import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/maps_service/driving_route.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../profile/domain/entities/add_card_result.dart';
import '../../../profile/presentation/screens/card_details_screen.dart';
import '../../../profile/presentation/widgets/no_saved_cards.dart';
import '../../../profile/presentation/widgets/payment_card_picker.dart';
import '../../../trip_history/presentation/widgets/trip_airport_card.dart';
import '../../../trip_history/presentation/widgets/trip_date_time.dart';
import '../../../trip_history/presentation/widgets/trip_info_card.dart';
import '../../../trip_history/presentation/widgets/trip_overview_card.dart';
import '../args/booking_confirmation_args.dart';
import '../args/booking_trip.dart';
import '../args/choose_location_args.dart';
import '../args/pickup_date_time_args.dart';
import '../args/ride_summary_args.dart';
import '../bloc/hourly_settings_cubit.dart';
import '../bloc/hourly_settings_state.dart';
import '../bloc/ride_estimate_cubit.dart';
import '../bloc/ride_summary_cubit.dart';
import '../bloc/ride_summary_state.dart';
import '../bloc/ride_trip_cubit.dart';
import '../bloc/ride_trip_state.dart';
import '../widgets/airport_details_sheet.dart';
import '../widgets/booked_hours_sheet.dart';
import '../widgets/fare_breakdown_card.dart';
import 'booking_confirmation_screen.dart';
import 'choose_location_screen.dart';
import 'choose_vehicle_screen.dart';
import 'pickup_date_time_screen.dart';

/// Ride Summary (same cards as Trip Details): the vehicle card; the trip
/// card (time with booked hours, the stops, booster seat / meet & greet
/// ticks); airport details (terminal, flight); the fare breakdown;
/// customer name (always shown) and
/// notes, locked until the edit icon; the payment card (radio) with Add card, or
/// the "No Saved Cards" empty state; Continue books and is disabled without a card.
class RideSummaryScreen extends StatelessWidget {
  const RideSummaryScreen({required this.args, super.key});

  final RideSummaryArgs args;

  static const String path = 'summary';
  static const String routeName = '${ChooseVehicleScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<RideSummaryCubit>()..loadCards()),
      // The stops (editable here) and the chosen vehicle's fare for them.
      BlocProvider(create: (_) => getIt<RideTripCubit>(param1: args)),
      // Hours offered for an hourly ride (cached by Where to?).
      BlocProvider(create: (_) => getIt<HourlySettingsCubit>()),
      // Drive time and distance when neither the estimate nor the booking
      // form's route gave them; hidden if this fails too.
      BlocProvider(
        create: (_) =>
            getIt<RideEstimateCubit>()
              ..fillIn(bookingTrip(draft: args.draft, vehicle: args.vehicle)),
      ),
    ],
    child: _RideSummaryView(args: args),
  );
}

class _RideSummaryView extends StatefulWidget {
  const _RideSummaryView({required this.args});

  final RideSummaryArgs args;

  @override
  State<_RideSummaryView> createState() => _RideSummaryViewState();
}

class _RideSummaryViewState extends State<_RideSummaryView> {
  late final TextEditingController _nameController;
  final _notesController = TextEditingController();
  final _nameFocus = FocusNode();
  final _notesFocus = FocusNode();

  /// The name stays locked until its edit icon is tapped; notes are editable.
  final _nameUnlocked = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // Eager: dispose() must not read the context.
    _nameController = TextEditingController(
      text: context.read<RideSummaryCubit>().customerName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    _nameUnlocked.dispose();
    _nameFocus.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  /// Edit icon on a stop: opens Choose Location on [field]; new stops
  /// re-estimate the fare here.
  Future<void> _chooseLocation(LocationField field) async {
    final cubit = context.read<RideTripCubit>();
    final draft = cubit.state.draft;
    final result = await context.push<ChosenLocations>(
      ChooseLocationScreen.routeName,
      extra: ChooseLocationArgs(
        focus: field,
        pickup: draft.pickup,
        dropOff: draft.dropOff,
        withDropOff: !draft.type.isHourly,
      ),
    );
    if (result == null || cubit.isClosed) return;
    await cubit.changeStops(result.pickup, result.dropOff);
  }

  /// Edit icon on the time: opens Pickup date on the current time.
  Future<void> _pickDateTime() async {
    final cubit = context.read<RideTripCubit>();
    final at = await context.push<DateTime>(
      PickupDateTimeScreen.routeName,
      extra: PickupDateTimeArgs(initial: cubit.state.draft.scheduledAt),
    );
    if (at != null && !cubit.isClosed) await cubit.changeTime(at);
  }

  /// Edit icon on the hours (Hourly): "Select Hours" on the current hours.
  Future<void> _pickHours() async {
    final cubit = context.read<RideTripCubit>();
    final hours = await pickBookedHours(
      context,
      selected: cubit.state.draft.bookedHours,
    );
    if (hours != null && !cubit.isClosed) await cubit.changeHours(hours);
  }

  /// Edit icon on Airport Details: terminal and flight number in a sheet.
  Future<void> _editAirport() async {
    final cubit = context.read<RideTripCubit>();
    final draft = cubit.state.draft;
    final details = await AirportDetailsSheet.show(
      context,
      terminal: draft.airportTerminal,
      flightNumber: draft.flightNumber,
    );
    if (details == null || cubit.isClosed) return;
    cubit.setAirportDetails(details.terminal, details.flightNumber);
  }

  /// Fare error → toast; a new fare → the drive time and distance it lacks.
  void _onTrip(BuildContext context, RideTripState trip) {
    final message = trip.errorMessage;
    if (message != null) alertService.showErrorMessage(message);
    if (trip.fareStatus.isLoading || trip.fareStatus.isInitial) return;
    unawaited(
      context.read<RideEstimateCubit>().fillIn(
        bookingTrip(draft: trip.draft, vehicle: trip.vehicle),
      ),
    );
  }

  /// Edit icon: unlocks the field, then focuses it once it is editable.
  void _unlock(ValueNotifier<bool> unlocked, FocusNode focus) {
    unlocked.value = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focus.requestFocus();
    });
  }

  Future<void> _addCard() async {
    final cubit = context.read<RideSummaryCubit>();
    final result = await context.push<AddCardResult>(
      CardDetailsScreen.addRouteName,
    );
    if (result == null || cubit.isClosed) return;
    // The response carries the saved card: no list refetch.
    await cubit.cardAdded(result.card);
  }

  void _continue() {
    context.unfocus();
    final trip = context.read<RideTripCubit>();
    // No fare for the new stops: explain and estimate again.
    if (trip.state.fareMissing) return unawaited(trip.fareUnavailable());
    unawaited(
      context.read<RideSummaryCubit>().book(
        trip.state.draft,
        vehicleId: trip.state.vehicle.id,
        customerName: _nameController.text,
        note: _notesController.text,
      ),
    );
  }

  /// Error → toast; booked → confirmation.
  void _onStatus(BuildContext context, RideSummaryState state) {
    final message = state.errorMessage;
    if (message != null) alertService.showErrorMessage(message);
    final booking = state.booking;
    if (!state.bookingStatus.isSuccess || booking == null) return;
    final trip = context.read<RideTripCubit>().state;
    unawaited(
      context.push<void>(
        BookingConfirmationScreen.routeName,
        extra: BookingConfirmationArgs(
          bookingId: booking.id,
          vehicle: trip.vehicle,
          draft: trip.draft
              .withRoute(context.read<RideEstimateCubit>().state)
              .copyWith(
                note: _notesController.text,
                meetAndGreetName: _nameController.text,
              ),
        ),
      ),
    );
  }

  /// The grey edit icon at the end of a stop.
  Widget _editStop(LocationField field, Key key, String label) =>
      _editIcon(key, label, () => unawaited(_chooseLocation(field)));

  /// "3 hours" like the date line, then a muted "· 60 miles included"
  /// when the hours include miles.
  Widget _hoursText(num hours, num? miles) {
    final (l10n, text) = (context.l10n, context.text);
    final muted = text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Text.rich(
      key: BookingWidgetKeys.rideSummaryHoursText,
      TextSpan(
        text: l10n.kHoursOption(hours),
        style: text.titleMedium,
        children: [
          if (miles != null && miles > 0)
            TextSpan(
              text: ' ${AppStrings.dotSeparator} ${l10n.kMilesIncluded(miles)}',
              style: muted,
            ),
        ],
      ),
    );
  }

  /// [child] with the grey edit icon at its end (pickup time, hours,
  /// Airport Details).
  Widget _editableLine(
    Widget child,
    Key key,
    String label,
    VoidCallback onTap,
  ) => Row(
    children: [
      Expanded(child: child),
      AppSpacing.hGapSm,
      _editIcon(key, label, onTap),
    ],
  );

  /// The grey edit icon (stops, pickup time, hours).
  Widget _editIcon(Key key, String label, VoidCallback onTap) =>
      PressableContainer(
        key: key,
        onTap: onTap,
        tooltip: label,
        child: SizedBox.square(
          dimension: AppSizes.fieldIcon,
          child: UniversalImage(
            path: Assets.svgs.edit.path,
            fit: BoxFit.scaleDown,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final cubit = context.read<RideSummaryCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<RideSummaryCubit, RideSummaryState>(
          listenWhen: (a, b) =>
              a.errorMessage != b.errorMessage ||
              a.bookingStatus != b.bookingStatus,
          listener: _onStatus,
        ),
        BlocListener<RideTripCubit, RideTripState>(
          listenWhen: (a, b) =>
              a.errorMessage != b.errorMessage || a.fareStatus != b.fareStatus,
          listener: _onTrip,
        ),
      ],
      // Booking (with the payment hold) can take several seconds: block the
      // screen with a message so it isn't tapped again or left mid-booking.
      child: AppLoadingOverlayListener<RideSummaryCubit, RideSummaryState>(
        isLoading: (state) => state.bookingStatus.isLoading,
        message: l10n.kBookingYourRide,
        child: AppScaffold(
          key: BookingWidgetKeys.rideSummaryPage,
          appBar: AppAppBar(title: l10n.kRideSummary),
          scrollable: true,
          body: BlocBuilder<RideSummaryCubit, RideSummaryState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Same cards as Trip Details: the vehicle, then the time
                // above the stops with the booking ticks below them.
                BlocBuilder<RideTripCubit, RideTripState>(
                  builder: (context, tripState) {
                    final trip = bookingTrip(
                      draft: tripState.draft,
                      vehicle: tripState.vehicle,
                    );
                    // Calculated on Choose your Ride (or after a stop
                    // change); no breakdown when it wasn't.
                    final estimate = tripState.vehicle.estimate;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BlocBuilder<RideEstimateCubit, DrivingRoute>(
                          builder: (context, route) => TripOverviewCard(
                            trip: bookingTrip(
                              draft: tripState.draft.withRoute(route),
                              vehicle: tripState.vehicle,
                            ),
                            vehicleKey: BookingWidgetKeys.rideSummaryVehicleRow,
                          ).skeletonize(loading: tripState.estimating),
                        ),
                        AppSpacing.vGapMd,
                        TripInfoCard(
                          trip: trip,
                          routeKey: BookingWidgetKeys.rideSummaryRouteBox,
                          pickupTrailing: _editStop(
                            LocationField.pickup,
                            BookingWidgetKeys.rideSummaryPickupEditIcon,
                            l10n.kEditPickup,
                          ),
                          dropOffTrailing: _editStop(
                            LocationField.dropOff,
                            BookingWidgetKeys.rideSummaryDropOffEditIcon,
                            l10n.kEditDropOff,
                          ),
                          boosterSeatKey:
                              BookingWidgetKeys.rideSummaryBoosterSeatRow,
                          onBoosterSeatChanged: (on) => unawaited(
                            context.read<RideTripCubit>().setBoosterSeat(on),
                          ),
                          onMeetAndGreetChanged: (on) => unawaited(
                            context.read<RideTripCubit>().setMeetAndGreet(on),
                          ),
                          meetAndGreetKey:
                              BookingWidgetKeys.rideSummaryMeetAndGreetRow,
                          header: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _editableLine(
                                Text(
                                  tripDateTime(context, trip),
                                  key:
                                      BookingWidgetKeys.rideSummaryDateTimeText,
                                  style: text.titleMedium,
                                ),
                                BookingWidgetKeys.rideSummaryDateTimeEditIcon,
                                l10n.kEditPickupTime,
                                () => unawaited(_pickDateTime()),
                              ),
                              if (trip.bookedHours case final hours?) ...[
                                AppSpacing.vGapSm,
                                _editableLine(
                                  BlocBuilder<
                                    HourlySettingsCubit,
                                    HourlySettingsState
                                  >(
                                    buildWhen: (a, b) =>
                                        a.settings != b.settings,
                                    builder: (context, hourly) => _hoursText(
                                      hours,
                                      hourly.settings?.includedMilesFor(hours),
                                    ),
                                  ),
                                  BookingWidgetKeys.rideSummaryHoursEditIcon,
                                  l10n.kEditHours,
                                  () => unawaited(_pickHours()),
                                ),
                              ],
                              // "When" apart from "where": the edit icons
                              // read as two groups, not one column.
                              AppSpacing.vGapMd,
                              const CommonDivider(),
                            ],
                          ),
                        ),
                        if (TripAirportCard.hasAny(trip)) ...[
                          AppSpacing.vGapLg,
                          _editableLine(
                            Text(l10n.kAirportDetails, style: text.titleMedium),
                            BookingWidgetKeys.rideSummaryAirportEditIcon,
                            l10n.kEditAirportDetails,
                            () => unawaited(_editAirport()),
                          ),
                          AppSpacing.vGapMd,
                          TripAirportCard(
                            key: BookingWidgetKeys.rideSummaryAirportCard,
                            trip: trip,
                            terminalKey:
                                BookingWidgetKeys.rideSummaryTerminalRow,
                            flightNumberKey:
                                BookingWidgetKeys.rideSummaryFlightNumberRow,
                          ),
                        ],
                        if (estimate != null) ...[
                          AppSpacing.vGapLg,
                          Text(l10n.kFareBreakdown, style: text.titleMedium),
                          AppSpacing.vGapMd,
                          FareBreakdownCard(
                            fare: estimate,
                            currencyCode: tripState.vehicle.currencyCode,
                            rowKey: BookingWidgetKeys.rideSummaryFareRow,
                            subtotalKey:
                                BookingWidgetKeys.rideSummaryFareSubtotalRow,
                            totalKey: BookingWidgetKeys.rideSummaryFareTotalRow,
                          ).skeletonize(loading: tripState.estimating),
                        ],
                      ],
                    );
                  },
                ),
                AppSpacing.vGapLg,
                // Customer name: always shown; sent as the meet & greet
                // sign name only when that service is chosen.
                Text(l10n.kCustomerDetails, style: text.titleMedium),
                AppSpacing.vGapMd,
                ValueListenableBuilder<bool>(
                  valueListenable: _nameUnlocked,
                  builder: (context, unlocked, _) => CustomFormField(
                    key: BookingWidgetKeys.rideSummaryNameField,
                    controller: _nameController,
                    focusNode: _nameFocus,
                    readOnly: !unlocked,
                    hintText: l10n.kCustomerName,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    suffixIcon: unlocked
                        ? null
                        : FieldIcon.trailing(
                            Assets.svgs.edit.path,
                            key: BookingWidgetKeys.rideSummaryNameEditLink,
                            semanticLabel: l10n.kEdit,
                            color: context.colors.onSurfaceVariant,
                            onTap: () => _unlock(_nameUnlocked, _nameFocus),
                          ),
                  ),
                ),
                AppSpacing.vGapLg,
                Text(l10n.kNotesTitle, style: text.titleMedium),
                AppSpacing.vGapMd,
                CustomFormField(
                  key: BookingWidgetKeys.rideSummaryNotesField,
                  controller: _notesController,
                  focusNode: _notesFocus,
                  hintText: l10n.kNotes,
                  maxLines: AppConstants.multilineFieldLines,
                  borderRadius: AppRadius.inputMultiline,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  maxLength: AppConstants.bookingNoteMaxLength,
                ),
                AppSpacing.vGapLg,
                Row(
                  children: [
                    Expanded(
                      child: Text(l10n.kPayment, style: text.titleMedium),
                    ),
                    // The empty state has its own add button.
                    if (!state.noCards)
                      AppTextLink(
                        key: BookingWidgetKeys.rideSummaryAddCardLink,
                        text: l10n.kAddCard,
                        underline: true,
                        color: context.colors.tertiary,
                        onTap: _addCard,
                      ),
                  ],
                ),
                AppSpacing.vGapMd,
                // No card: the Payment page's empty state (Add your card, or
                // Retry a failed load); Continue stays disabled until a card
                // is selected.
                AppAnimatedSwitcher(
                  child: state.noCards
                      ? NoSavedCards(
                          key: BookingWidgetKeys.rideSummaryNoCardsState,
                          buttonKey: BookingWidgetKeys.rideSummaryNoCardsButton,
                          inline: true,
                          onAdd: _addCard,
                          onRetry: state.cardsFailed
                              ? () => unawaited(cubit.loadCards())
                              : null,
                        )
                      : PaymentCardPicker(
                          cards: state.cards,
                          selectedId: state.selectedCardId,
                          onSelect: cubit.selectCard,
                          tileKey: BookingWidgetKeys.rideSummaryCardTile,
                          loading: state.loadingCards,
                        ),
                ),
                AppSpacing.vGapLg,
              ],
            ),
          ),
          bottomAction: BlocBuilder<RideSummaryCubit, RideSummaryState>(
            buildWhen: (a, b) =>
                a.bookingStatus != b.bookingStatus || a.canBook != b.canBook,
            builder: (context, state) =>
                BlocSelector<RideTripCubit, RideTripState, bool>(
                  // Waits for the fare of changed stops.
                  selector: (trip) => trip.estimating,
                  builder: (context, estimating) => AppButton.primary(
                    key: BookingWidgetKeys.rideSummaryContinueButton,
                    label: l10n.kContinue,
                    isLoading: state.bookingStatus.isLoading,
                    onPressed: state.canBook && !estimating ? _continue : null,
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
