import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/vehicle_option.dart';
import '../args/booking_confirmation_args.dart';
import '../args/choose_vehicle_args.dart';
import '../bloc/choose_vehicle_cubit.dart';
import '../bloc/choose_vehicle_state.dart';
import 'booking_confirmation_screen.dart';
import 'booking_request_screen.dart';

/// Choose your Ride: route summary, one card per vehicle (selected = black),
/// Book Now.
class ChooseVehicleScreen extends StatelessWidget {
  const ChooseVehicleScreen({required this.args, super.key});

  final ChooseVehicleArgs args;

  static const String path = 'vehicle';
  static const String routeName = '${BookingRequestScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<ChooseVehicleCubit>(),
      child: AppScaffold(
        key: BookingWidgetKeys.chooseVehiclePage,
        appBar: AppAppBar(title: l10n.kChooseRide),
        scrollable: true,
        body: BlocBuilder<ChooseVehicleCubit, ChooseVehicleState>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacing.vGapMd,
              Text(
                l10n.kChooseYourRide,
                key: BookingWidgetKeys.chooseVehicleTitleText,
                style: context.text.headlineLarge,
              ),
              AppSpacing.vGapLg,
              _RouteSummary(args: args, distanceKm: state.distanceKm),
              for (final option in state.options) ...[
                AppSpacing.vGapMd,
                _VehicleCard(
                  key: BookingWidgetKeys.vehicleCard(option.id),
                  option: option,
                  selected: option.id == state.selectedId,
                  onTap: () =>
                      context.read<ChooseVehicleCubit>().select(option.id),
                ),
              ],
              AppSpacing.vGapMd,
            ],
          ),
        ),
        bottomAction: Builder(
          builder: (context) => AppButton.primary(
            key: BookingWidgetKeys.chooseVehicleBookNowButton,
            label: l10n.kBookNow,
            onPressed: () => _bookNow(context),
          ),
        ),
      ),
    );
  }

  /// Opens the confirmation for the selected vehicle.
  // TODO(booking): create the booking through the API first.
  void _bookNow(BuildContext context) {
    final state = context.read<ChooseVehicleCubit>().state;
    final vehicle = state.options
        .where((o) => o.id == state.selectedId)
        .firstOrNull;
    if (vehicle == null) return;
    unawaited(
      context.push<void>(
        BookingConfirmationScreen.routeName,
        extra: BookingConfirmationArgs(
          vehicle: vehicle,
          pickup: args.pickup,
          dropOff: args.dropOff,
          scheduledAt: args.scheduledAt,
          distanceKm: state.distanceKm,
        ),
      ),
    );
  }
}

/// "Home → TechHub | 3.4km" pill (pickup only for hourly rides).
class _RouteSummary extends StatelessWidget {
  const _RouteSummary({required this.args, required this.distanceKm});

  final ChooseVehicleArgs args;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (dropOff, distance) = (args.dropOff, distanceKm);
    return Container(
      key: BookingWidgetKeys.chooseVehicleRouteSummary,
      padding: AppSpacing.inputLg,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: AppRadius.input,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: Text(
        dropOff == null || distance == null
            ? args.pickup.label
            : context.l10n.kRouteSummary(
                args.pickup.label,
                dropOff.label,
                NumberFormat('#,##0.#').format(distance),
              ),
        style: context.text.bodyLarge,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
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
    super.key,
  });

  final VehicleOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final onCard = selected ? colors.onPrimary : colors.onSurface;
    final imageUrl = option.imageUrl;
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
            // TODO(icon): car image placeholder when the vehicle has none.
            if (imageUrl != null)
              Positioned.fill(
                child: Align(
                  alignment: AlignmentDirectional.bottomEnd,
                  child: FractionallySizedBox(
                    widthFactor: AppSizes.vehicleCardImageWidthFactor,
                    child: UniversalImage.network(
                      imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: AppSpacing.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.name,
                    style: text.headlineSmall?.copyWith(color: onCard),
                  ),
                  Text(
                    option.tagline,
                    style: text.bodySmall?.copyWith(color: colors.tertiary),
                  ),
                  AppSpacing.vGapSm,
                  Text(
                    CurrencyUtils.format(
                      option.fare,
                      currencyCode: option.currencyCode,
                    ),
                    style: text.headlineSmall?.copyWith(color: onCard),
                  ),
                  if (option.isEstimate)
                    Text(
                      context.l10n.kEstimatedFare,
                      style: text.bodySmall?.copyWith(color: onCard),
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
