import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/vehicle_option.dart';
import '../args/choose_vehicle_args.dart';
import '../args/ride_summary_args.dart';
import '../bloc/choose_vehicle_cubit.dart';
import '../bloc/choose_vehicle_state.dart';
import '../widgets/vehicle_info_dialog.dart';
import 'booking_request_screen.dart';
import 'ride_summary_screen.dart';

/// Choose your Ride: route summary, one card per vehicle (selected = black),
/// Book Now.
class ChooseVehicleScreen extends StatelessWidget {
  const ChooseVehicleScreen({required this.args, super.key});

  final ChooseVehicleArgs args;

  static const String path = 'vehicle';
  static const String routeName = '${BookingRequestScreen.routeName}/$path';

  /// Same-shaped cards shown as a skeleton during the first load.
  static final List<VehicleOption> _placeholders = List.unmodifiable([
    for (var i = 0; i < AppConstants.skeletonItemCount; i++)
      VehicleOption(
        id: '$i',
        name: AppStrings.emptyValue,
        tagline: AppStrings.emptyValue,
        currencyCode: AppConstants.currencyCode,
      ),
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<ChooseVehicleCubit>()..load(args.draft),
      child: BlocListener<ChooseVehicleCubit, ChooseVehicleState>(
        listenWhen: (a, b) => a.errorMessage != b.errorMessage,
        listener: (_, state) {
          final message = state.errorMessage;
          if (message != null) alertService.showErrorMessage(message);
        },
        child: AppScaffold(
          key: BookingWidgetKeys.chooseVehiclePage,
          appBar: AppAppBar(title: l10n.kChooseRide),
          scrollable: true,
          body: BlocBuilder<ChooseVehicleCubit, ChooseVehicleState>(
            builder: (context, state) {
              final loading =
                  state.options.isEmpty &&
                  (state.apiStatus.isLoading || state.apiStatus.isInitial);
              final options = loading ? _placeholders : state.options;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RouteSummary(args: args),
                  if (!loading && options.isEmpty) ...[
                    AppSpacing.vGapXl,
                    AppEmptyState(
                      key: BookingWidgetKeys.chooseVehicleEmptyState,
                      title: l10n.kNoVehiclesTitle,
                      message: l10n.kNoVehiclesMessage,
                      action: AppButton.secondary(
                        key: BookingWidgetKeys.chooseVehicleRetryButton,
                        label: l10n.kRetry,
                        onPressed: () =>
                            context.read<ChooseVehicleCubit>().retry(),
                      ),
                    ),
                  ],
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final option in options) ...[
                        AppSpacing.vGapMd,
                        _VehicleCard(
                          key: BookingWidgetKeys.vehicleCard(option.id),
                          option: option,
                          estimating: state.estimating,
                          // Point-to-point fares are recalculated from the
                          // real ride; hourly ones are fixed.
                          isEstimate: !args.draft.type.isHourly,
                          selected: !loading && option.id == state.selectedId,
                          onTap: () => context
                              .read<ChooseVehicleCubit>()
                              .select(option.id),
                        ),
                      ],
                    ],
                  ).skeletonize(loading: loading),
                  AppSpacing.vGapMd,
                ],
              );
            },
          ),
          bottomAction: BlocBuilder<ChooseVehicleCubit, ChooseVehicleState>(
            buildWhen: (a, b) =>
                a.selected != b.selected || a.estimating != b.estimating,
            builder: (context, state) {
              final selected = state.selected;
              // Disabled while the selected fare is still being estimated;
              // a vehicle without a fare can't be booked.
              final VoidCallback? onPressed = switch (selected) {
                null => null,
                VehicleOption(fare: null) when state.estimating => null,
                VehicleOption(fare: null) => () => unawaited(
                  context.read<ChooseVehicleCubit>().fareUnavailable(),
                ),
                final VehicleOption vehicle => () => _continue(
                  context,
                  vehicle,
                ),
              };
              return AppButton.primary(
                key: BookingWidgetKeys.chooseVehicleBookNowButton,
                label: l10n.kContinue,
                onPressed: onPressed,
              );
            },
          ),
        ),
      ),
    );
  }

  /// Opens Ride Summary for the selected vehicle.
  void _continue(BuildContext context, VehicleOption vehicle) => unawaited(
    context.push<void>(
      RideSummaryScreen.routeName,
      extra: RideSummaryArgs(draft: args.draft, vehicle: vehicle),
    ),
  );
}

/// Pickup / drop-off card (pickup only for hourly rides).
class _RouteSummary extends StatelessWidget {
  const _RouteSummary({required this.args});

  final ChooseVehicleArgs args;

  @override
  Widget build(BuildContext context) {
    final draft = args.draft;
    // Narrow screens: one line per address, so more vehicles fit.
    final narrow = MediaQuery.sizeOf(context).width < AppBreakpoints.narrow;
    return RouteCard(
      key: BookingWidgetKeys.chooseVehicleRouteSummary,
      pickup: draft.pickup.label,
      dropOff: draft.type.isHourly ? null : draft.dropOff?.label,
      addressMaxLines: narrow ? 1 : null,
    );
  }
}

/// Vehicle card: name, tagline, fare and the car image bleeding off the end
/// edge. Selected = black, otherwise light gray with a hairline border.
class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.option,
    required this.selected,
    required this.onTap,
    this.estimating = false,
    this.isEstimate = false,
    super.key,
  });

  final VehicleOption option;

  /// The fare is still being estimated: its text shows a skeleton.
  final bool estimating;

  /// Shows "(Estimated Fare)" under the fare.
  final bool isEstimate;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final onCard = selected ? colors.onPrimary : colors.onSurface;
    final (imageUrl, fare) = (option.imageUrl, option.fare);
    final fareStyle = text.headlineSmall?.copyWith(color: onCard);
    final noteStyle = text.bodySmall?.copyWith(color: onCard);
    return PressableContainer(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceContainerHighest,
          borderRadius: AppRadius.tripCard,
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: AppSizes.borderThin,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: FractionallySizedBox(
                  widthFactor: AppSizes.vehicleCardImageWidthFactor,
                  child: VehicleImage(imageUrl),
                ),
              ),
            ),
            Padding(
              padding: AppSpacing.card,
              // Narrow screens: the text keeps to the start, clear of the
              // whole car image, which is never clipped.
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor:
                    MediaQuery.sizeOf(context).width < AppBreakpoints.narrow
                    ? 1 - AppSizes.vehicleCardImageWidthFactor
                    : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ⓘ right after the name; opens the vehicle's details.
                    Row(
                      children: [
                        Flexible(
                          child: WordFitText(
                            option.name,
                            style: text.headlineSmall?.copyWith(color: onCard),
                          ),
                        ),
                        PressableContainer(
                          key: BookingWidgetKeys.vehicleInfoButton(option.id),
                          tooltip: context.l10n.kVehicleInfo,
                          onTap: () => unawaited(
                            VehicleInfoDialog.show(context, option),
                          ),
                          child: UniversalImage(
                            path: Assets.svgs.info.path,
                            width: AppSizes.iconXs,
                            height: AppSizes.iconXs,
                            color: selected ? onCard : colors.onSurfaceVariant,
                          ).withPadding(AppSpacing.allSm),
                        ),
                      ],
                    ),
                    Text(
                      option.tagline.sentenceCase,
                      style: text.bodySmall?.copyWith(color: colors.tertiary),
                    ),
                    AppSpacing.vGapSm,
                    // Counts up to the fare. While it's being estimated the
                    // amount stays empty and a typed "Estimating fare…" takes
                    // the "(Estimated Fare)" line.
                    AppAnimatedSwitcher(
                      child: fare != null
                          ? CountUpText(
                              fare,
                              format: (value) => CurrencyUtils.format(
                                value,
                                currencyCode: option.currencyCode,
                              ),
                              style: fareStyle,
                            )
                          : estimating
                          ? const SizedBox.shrink()
                          : Text(AppStrings.emptyValue, style: fareStyle),
                    ),
                    AppAnimatedSwitcher(
                      child: fare == null && estimating
                          ? TypewriterText(
                              context.l10n.kEstimatingFare,
                              style: noteStyle,
                            )
                          : isEstimate
                          ? Text(context.l10n.kEstimatedFare, style: noteStyle)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
