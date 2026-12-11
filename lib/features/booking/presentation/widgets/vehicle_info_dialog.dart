import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/vehicle_option.dart';

/// Choose Ride → info: the vehicle's image, name, tagline, passenger /
/// luggage capacity and perks, in the app dialog.
class VehicleInfoDialog extends StatelessWidget {
  const VehicleInfoDialog({required this.option, super.key});

  final VehicleOption option;

  static Future<void> show(BuildContext context, VehicleOption option) =>
      showDialog<void>(
        context: context,
        builder: (_) => VehicleInfoDialog(
          key: BookingWidgetKeys.vehicleInfoDialog,
          option: option,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final imageUrl = option.imageUrl;
    final (passengers, luggage) = (
      option.passengerCapacity,
      option.luggageCapacity,
    );
    final perks = [
      if (option.freeWaitingMins case final mins? when mins > 0)
        l10n.kFreeWaitMinutes(mins),
      if (option.minBookingHours case final hours? when hours > 0)
        l10n.kMinBookingHours(hours),
      if (option.hourlyBookingDetails case final details?
          when details.isNotEmpty)
        details,
      // TODO(vehicle-info): the design's other perks (all-inclusive rates,
      // free internet, chauffeur, meet & greet, free cancellation) aren't in
      // the API; show them only once the API sends them (no static text).
    ];
    return AppDialogFrame(
      title: option.name,
      message: option.tagline,
      closeKey: BookingWidgetKeys.vehicleInfoCloseButton,
      icon: imageUrl == null
          ? null
          : UniversalImage.network(imageUrl, fit: BoxFit.contain),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (passengers != null || luggage != null)
            _InfoBox(
              padding: AppSpacing.vMd,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    if (passengers != null)
                      Expanded(
                        child: _Capacity(
                          key: BookingWidgetKeys.vehicleInfoPassengersText,
                          icon: Assets.svgs.passengers.path,
                          label: l10n.kMaxPassengers,
                          count: passengers,
                        ),
                      ),
                    if (passengers != null && luggage != null)
                      VerticalDivider(color: colors.outlineVariant),
                    if (luggage != null)
                      Expanded(
                        child: _Capacity(
                          key: BookingWidgetKeys.vehicleInfoLuggageText,
                          icon: Assets.svgs.luggage.path,
                          label: l10n.kMaxLuggage,
                          count: luggage,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (perks.isNotEmpty) ...[
            AppSpacing.vGapMd,
            _InfoBox(
              key: BookingWidgetKeys.vehicleInfoPerksList,
              padding: AppSpacing.allMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, perk) in perks.indexed) ...[
                    if (i > 0) AppSpacing.vGapMd,
                    _Perk(perk),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tinted rounded panel; the capacity row and the perks share it so the
/// dialog's two blocks line up edge to edge.
class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.padding, required this.child, super.key});

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHighest,
      borderRadius: AppRadius.rLg,
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// Icon over "Max N".
class _Capacity extends StatelessWidget {
  const _Capacity({
    required this.icon,
    required this.label,
    required this.count,
    super.key,
  });

  final String icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      UniversalImage(
        path: icon,
        width: AppSizes.iconLg,
        height: AppSizes.iconLg,
        color: context.colors.onSurface,
        semanticLabel: label,
      ),
      AppSpacing.vGapXs,
      Text(context.l10n.kMaxCount(count), style: context.text.titleMedium),
    ],
  );
}

/// Gold star + perk line.
class _Perk extends StatelessWidget {
  const _Perk(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      UniversalImage(
        path: Assets.svgs.star.path,
        width: AppSizes.iconSm,
        height: AppSizes.iconSm,
        color: context.colors.tertiary,
      ),
      AppSpacing.hGapMd,
      Expanded(child: Text(label, style: context.text.bodyMedium)),
    ],
  );
}
