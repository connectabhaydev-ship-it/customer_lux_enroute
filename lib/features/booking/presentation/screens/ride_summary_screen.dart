import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/maps_service/driving_route.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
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
import '../args/ride_summary_args.dart';
import '../bloc/ride_estimate_cubit.dart';
import '../bloc/ride_summary_cubit.dart';
import '../bloc/ride_summary_state.dart';
import '../widgets/fare_breakdown_card.dart';
import 'booking_confirmation_screen.dart';
import 'choose_vehicle_screen.dart';

/// Ride Summary (same cards as Trip Details): the vehicle card; the trip
/// card (time with booked hours, the stops, booster seat / meet & greet
/// ticks); airport details (terminal, flight); the fare breakdown;
/// customer name and
/// notes, locked until "Edit"; the payment card (radio) with Add card, or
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

  /// The name stays locked until its "Edit" is tapped; notes are editable.
  final _nameUnlocked = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // Eager: the field may never build (no meet & greet), and dispose()
    // must not read the context.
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

  RideSummaryArgs get _args => widget.args;

  /// "Edit": unlocks the field, then focuses it once it is editable.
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
    unawaited(
      context.read<RideSummaryCubit>().book(
        _args.draft,
        vehicleId: _args.vehicle.id,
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
    unawaited(
      context.push<void>(
        BookingConfirmationScreen.routeName,
        extra: BookingConfirmationArgs(
          bookingId: booking.id,
          vehicle: _args.vehicle,
          draft: _args.draft
              .withRoute(context.read<RideEstimateCubit>().state)
              .copyWith(
                note: _notesController.text,
                meetAndGreetName: _nameController.text,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final cubit = context.read<RideSummaryCubit>();
    final trip = bookingTrip(draft: _args.draft, vehicle: _args.vehicle);
    // Calculated on Choose your Ride; no breakdown when it wasn't.
    final estimate = _args.vehicle.estimate;
    return BlocListener<RideSummaryCubit, RideSummaryState>(
      listenWhen: (a, b) =>
          a.errorMessage != b.errorMessage ||
          a.bookingStatus != b.bookingStatus,
      listener: _onStatus,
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
                BlocBuilder<RideEstimateCubit, DrivingRoute>(
                  builder: (context, route) => TripOverviewCard(
                    trip: bookingTrip(
                      draft: _args.draft.withRoute(route),
                      vehicle: _args.vehicle,
                    ),
                    vehicleKey: BookingWidgetKeys.rideSummaryVehicleRow,
                  ),
                ),
                AppSpacing.vGapMd,
                TripInfoCard(
                  trip: trip,
                  routeKey: BookingWidgetKeys.rideSummaryRouteBox,
                  boosterSeatKey: BookingWidgetKeys.rideSummaryBoosterSeatRow,
                  meetAndGreetKey: BookingWidgetKeys.rideSummaryMeetAndGreetRow,
                  header: Text(
                    tripDateTimeWithHours(context, trip),
                    key: BookingWidgetKeys.rideSummaryDateTimeText,
                    style: text.titleMedium,
                  ),
                ),
                if (TripAirportCard.hasAny(trip)) ...[
                  AppSpacing.vGapLg,
                  Text(l10n.kAirportDetails, style: text.titleMedium),
                  AppSpacing.vGapMd,
                  TripAirportCard(
                    key: BookingWidgetKeys.rideSummaryAirportCard,
                    trip: trip,
                    terminalKey: BookingWidgetKeys.rideSummaryTerminalRow,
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
                    currencyCode: _args.vehicle.currencyCode,
                    rowKey: BookingWidgetKeys.rideSummaryFareRow,
                    subtotalKey: BookingWidgetKeys.rideSummaryFareSubtotalRow,
                    totalKey: BookingWidgetKeys.rideSummaryFareTotalRow,
                  ),
                ],
                AppSpacing.vGapLg,
                // Meet & greet sign name: only when the service was chosen.
                if (_args.draft.meetAndGreet) ...[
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
                      suffix: unlocked
                          ? null
                          : FieldSuffixLink(
                              key: BookingWidgetKeys.rideSummaryNameEditLink,
                              text: l10n.kEdit,
                              color: context.colors.tertiary,
                              onTap: () => _unlock(_nameUnlocked, _nameFocus),
                            ),
                    ),
                  ),
                  AppSpacing.vGapLg,
                ],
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
            builder: (context, state) => AppButton.primary(
              key: BookingWidgetKeys.rideSummaryContinueButton,
              label: l10n.kContinue,
              isLoading: state.bookingStatus.isLoading,
              onPressed: state.canBook ? _continue : null,
            ),
          ),
        ),
      ),
    );
  }
}
