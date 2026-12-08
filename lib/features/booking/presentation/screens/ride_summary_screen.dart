import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../profile/domain/entities/add_card_result.dart';
import '../../../profile/domain/entities/payment_method_entity.dart';
import '../../../profile/presentation/screens/card_details_screen.dart';
import '../../../profile/presentation/widgets/payment_card_text.dart';
import '../../../trip_history/presentation/widgets/trip_date_time.dart';
import '../../../trip_history/presentation/widgets/trip_extra_details.dart';
import '../../../trip_history/presentation/widgets/trip_route_box.dart';
import '../../../trip_history/presentation/widgets/trip_section.dart';
import '../../../trip_history/presentation/widgets/trip_vehicle_row.dart';
import '../args/booking_confirmation_args.dart';
import '../args/booking_trip.dart';
import '../args/ride_summary_args.dart';
import '../bloc/ride_summary_cubit.dart';
import '../bloc/ride_summary_state.dart';
import '../widgets/fare_breakdown_card.dart';
import 'booking_confirmation_screen.dart';
import 'choose_vehicle_screen.dart';

/// Ride Summary: the vehicle, time and route plus the Where to? choices
/// (hours, airport details, extras) as read-only lines; the fare breakdown;
/// customer name and
/// notes, locked until "Edit"; the payment card (radio) with Add card; Continue books.
class RideSummaryScreen extends StatelessWidget {
  const RideSummaryScreen({required this.args, super.key});

  final RideSummaryArgs args;

  static const String path = 'summary';
  static const String routeName = '${ChooseVehicleScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RideSummaryCubit>()..loadCards(),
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

  /// Same-shaped rows shown as a skeleton during the first load.
  static final List<PaymentMethodEntity> _placeholders = List.unmodifiable([
    for (var i = 0; i < AppConstants.skeletonItemCount; i++)
      PaymentMethodEntity(id: '$i', maskedCard: AppStrings.maskedCardPrefix),
  ]);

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
          draft: _args.draft.copyWith(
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
      child: AppScaffold(
        key: BookingWidgetKeys.rideSummaryPage,
        appBar: AppAppBar(title: l10n.kRideSummary),
        scrollable: true,
        body: BlocBuilder<RideSummaryCubit, RideSummaryState>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacing.vGapSm,
              TripSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TripVehicleRow(
                      key: BookingWidgetKeys.rideSummaryVehicleRow,
                      trip: trip,
                    ),
                    AppSpacing.vGapSmd,
                    Text(
                      tripDateTime(context, trip),
                      key: BookingWidgetKeys.rideSummaryDateTimeText,
                      style: text.labelMedium,
                    ),
                    AppSpacing.vGapSm,
                    TripRouteBox(
                      key: BookingWidgetKeys.rideSummaryRouteBox,
                      trip: trip,
                      onCard: true,
                    ),
                    if (trip.hasExtras) ...[
                      AppSpacing.vGapSmd,
                      TripExtraDetails(
                        trip: trip,
                        hoursKey: BookingWidgetKeys.rideSummaryHoursRow,
                        terminalKey: BookingWidgetKeys.rideSummaryTerminalRow,
                        flightNumberKey:
                            BookingWidgetKeys.rideSummaryFlightNumberRow,
                        meetAndGreetKey:
                            BookingWidgetKeys.rideSummaryMeetAndGreetRow,
                        boosterSeatKey:
                            BookingWidgetKeys.rideSummaryBoosterSeatRow,
                      ),
                    ],
                  ],
                ),
              ),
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
                    contentPadding: AppSpacing.inputLg,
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
                contentPadding: AppSpacing.inputLg,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                minLines: 1,
                maxLines: AppConstants.bookingNoteMaxLines,
                maxLength: AppConstants.bookingNoteMaxLength,
              ),
              AppSpacing.vGapLg,
              Row(
                children: [
                  Expanded(child: Text(l10n.kPayment, style: text.titleMedium)),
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
              _CardList(
                cards: state.loadingCards ? _placeholders : state.cards,
                selectedId: state.loadingCards ? null : state.selectedCardId,
                onSelect: cubit.selectCard,
              ).skeletonize(loading: state.loadingCards),
              AppSpacing.vGapLg,
            ],
          ),
        ),
        bottomAction: BlocBuilder<RideSummaryCubit, RideSummaryState>(
          buildWhen: (a, b) =>
              a.bookingStatus != b.bookingStatus ||
              a.loadingCards != b.loadingCards,
          builder: (context, state) => AppButton.primary(
            key: BookingWidgetKeys.rideSummaryContinueButton,
            label: l10n.kContinue,
            isLoading: state.bookingStatus.isLoading,
            onPressed: state.loadingCards ? null : _continue,
          ),
        ),
      ),
    );
  }
}

/// Saved cards; tapping a row selects it (radio on the end).
class _CardList extends StatelessWidget {
  const _CardList({
    required this.cards,
    required this.selectedId,
    required this.onSelect,
  });

  final List<PaymentMethodEntity> cards;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) ...[
          Semantics(
            selected: card.id == selectedId,
            child: AppTile(
              key: BookingWidgetKeys.rideSummaryCardTile(card.id),
              shape: AppTileShape.card,
              leadingSize: AppSizes.menuIconBox,
              leading: AppIconBox(
                child: UniversalImage(path: card.scheme.logoPath),
              ),
              title: card.title(l10n),
              subtitle: card.maskedLabel,
              trailing: AppRadio(selected: card.id == selectedId),
              onTap: () => onSelect(card.id),
            ),
          ),
          if (card != cards.last) AppSpacing.vGapMd,
        ],
      ],
    );
  }
}
