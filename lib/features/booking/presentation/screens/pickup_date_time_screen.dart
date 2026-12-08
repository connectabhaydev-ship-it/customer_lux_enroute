import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../args/pickup_date_time_args.dart';
import '../bloc/pickup_date_time_cubit.dart';
import '../bloc/pickup_date_time_state.dart';
import 'booking_request_screen.dart';

/// Pickup date: "Book a Car" card with a calendar, time slots, the chosen
/// "Event" and Schedule, which returns the date and time.
class PickupDateTimeScreen extends StatelessWidget {
  const PickupDateTimeScreen({required this.args, super.key});

  final PickupDateTimeArgs args;

  static const String path = 'date-time';
  static const String routeName = '${BookingRequestScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PickupDateTimeCubit>()..start(args.initial),
      child: AppScaffold(
        key: BookingWidgetKeys.pickupDateTimePage,
        appBar: AppAppBar(title: context.l10n.kPickupDate),
        scrollable: true,
        body: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [AppSpacing.vGapMd, _ScheduleCard(), AppSpacing.vGapMd],
        ),
      ),
    );
  }
}

/// "9:00 am" (time slots and the Event line).
String _slotTime(DateTime at) =>
    DateTimeUtils.format(at, 'h:mm a').toLowerCase();

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final cubit = context.read<PickupDateTimeCubit>();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: BlocBuilder<PickupDateTimeCubit, PickupDateTimeState>(
        builder: (context, state) {
          final selected = state.selected;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _CardHeader(),
                  AppSpacing.vGapMd,
                  const CommonDivider(),
                  AppSpacing.vGapLg,
                  AppCalendar(
                    key: BookingWidgetKeys.pickupDateTimeCalendar,
                    month: state.month,
                    selected: state.day,
                    firstDate: state.firstDate,
                    lastDate: state.lastDate,
                    onMonthChanged: cubit.showMonth,
                    onSelected: cubit.selectDay,
                  ),
                ],
              ).withPadding(AppSpacing.card),
              const CommonDivider(),
              AppSpacing.vGapMd,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.hMd,
                child: Row(
                  children: [
                    for (final at in state.slots) ...[
                      if (at != state.slots.first) AppSpacing.hGapSmd,
                      _TimeSlotChip(
                        at: at,
                        selected: at == selected,
                        onTap: () => cubit.selectSlot(at),
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.vGapLg,
              if (selected != null)
                Text.rich(
                  key: BookingWidgetKeys.pickupDateTimeEventText,
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${l10n.kEvent} ',
                        style: context.text.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      TextSpan(
                        text: l10n.kDateAtTime(
                          DateTimeUtils.format(selected, 'MMMM d'),
                          _slotTime(selected),
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
              AppSpacing.vGapLg,
              AppButton.primary(
                key: BookingWidgetKeys.pickupDateTimeScheduleButton,
                label: l10n.kSchedule,
                onPressed: selected == null
                    ? null
                    : () => context.pop<DateTime>(selected),
              ).withPadding(AppSpacing.hSmd),
              AppSpacing.vGapMd,
            ],
          );
        },
      ),
    );
  }
}

/// A time slot chip that scrolls itself into view of the slot row when it is
/// the selected one: on open (jump) and when the selection changes (animated).
class _TimeSlotChip extends StatefulWidget {
  const _TimeSlotChip({
    required this.at,
    required this.selected,
    required this.onTap,
  });

  final DateTime at;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TimeSlotChip> createState() => _TimeSlotChipState();
}

class _TimeSlotChipState extends State<_TimeSlotChip> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _reveal(animate: false);
  }

  @override
  void didUpdateWidget(_TimeSlotChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && (!oldWidget.selected || oldWidget.at != widget.at)) {
      _reveal(animate: true);
    }
  }

  /// Centres this chip in the horizontal slot row only (not the page).
  void _reveal({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      final scrollable = Scrollable.maybeOf(context);
      if (box == null || scrollable == null) return;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      scrollable.position.ensureVisible(
        box,
        alignment: 0.5,
        duration: animate && !reduceMotion ? AppMotion.normal : Duration.zero,
        curve: AppMotion.standard,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppChip(
      key: BookingWidgetKeys.pickupTimeSlot(
        DateTimeUtils.format(widget.at, 'HH:mm'),
      ),
      label: _slotTime(widget.at),
      selected: widget.selected,
      onTap: widget.onTap,
    );
  }
}

/// Round calendar icon, "Book a Car" and "Schedule your ride now".
class _CardHeader extends StatelessWidget {
  const _CardHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        AppIconBox(
          circle: true,
          elevated: false,
          child: UniversalImage(
            path: Assets.svgs.calendar.path,
            width: AppSizes.iconMd,
            height: AppSizes.iconMd,
          ),
        ),
        AppSpacing.hGapMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.kBookACar, style: context.text.titleMedium),
              AppSpacing.vGapXs,
              Text(l10n.kScheduleYourRideNow, style: context.text.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
