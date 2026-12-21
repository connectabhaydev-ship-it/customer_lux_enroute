import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/vehicle_option.dart';

/// Choose Ride → info ("Ride Information"): the vehicle's image, name,
/// subtitle (or tagline), passenger / luggage capacity cards and perks.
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
    final text = context.text;
    final l10n = context.l10n;
    final imageUrl = option.imageUrl;
    final tagline = option.tagline.sentenceCase;
    final subtitle = option.subtitle?.sentenceCase;
    final (passengers, luggage) = (
      option.passengerCapacity,
      option.luggageCapacity,
    );
    final perks = option.perkTexts;
    return Dialog(
      key: CommonWidgetKeys.dialog,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: context.screenHeight * AppSizes.dialogMaxHeightFactor,
        ),
        // The header stays put (close always visible); the rest scrolls.
        child: Padding(
          padding: AppSpacing.allLg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.kRideInformation,
                      key: CommonWidgetKeys.dialogTitle,
                      style: text.headlineSmall,
                    ),
                  ),
                  AppSpacing.hGapSm,
                  AppCircleButton.close(
                    key: BookingWidgetKeys.vehicleInfoCloseButton,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (imageUrl != null) ...[
                        AppSpacing.vGapLg,
                        _OutlinedBox(
                          // Inset past the corner curve so the clip never cuts the car.
                          padding: AppSpacing.allSm,
                          child: AspectRatio(
                            aspectRatio: AppSizes.confirmationCarAspectRatio,
                            child: UniversalImage.network(
                              imageUrl,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                      AppSpacing.vGapLg,
                      Center(
                        child: WordFitText(
                          option.name,
                          key: BookingWidgetKeys.vehicleInfoNameText,
                          style: text.headlineLarge,
                        ),
                      ),
                      if (subtitle != null) ...[
                        AppSpacing.vGapXs,
                        Text(
                          l10n.kInParentheses(subtitle),
                          key: BookingWidgetKeys.vehicleInfoSubtitleText,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ] else if (tagline.isNotEmpty) ...[
                        AppSpacing.vGapXs,
                        Text(
                          l10n.kInParentheses(tagline),
                          key: BookingWidgetKeys.vehicleInfoTaglineText,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (passengers != null || luggage != null) ...[
                        AppSpacing.vGapLg,
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (passengers != null)
                                Expanded(
                                  child: _Capacity(
                                    key: BookingWidgetKeys
                                        .vehicleInfoPassengersText,
                                    icon: Assets.svgs.passengers.path,
                                    label: l10n.kMaxPassengers,
                                    count: passengers,
                                  ),
                                ),
                              if (passengers != null && luggage != null)
                                AppSpacing.hGapMd,
                              if (luggage != null)
                                Expanded(
                                  child: _Capacity(
                                    key: BookingWidgetKeys
                                        .vehicleInfoLuggageText,
                                    icon: Assets.svgs.luggage.path,
                                    label: l10n.kMaxLuggage,
                                    count: luggage,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (perks.isNotEmpty) ...[
                        AppSpacing.vGapLg,
                        Column(
                          key: BookingWidgetKeys.vehicleInfoPerksList,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, perk) in perks.indexed) ...[
                              if (i > 0) AppSpacing.vGapMd,
                              _Perk(perk),
                            ],
                          ],
                        ),
                      ],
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
}

/// Rounded panel with a hairline border (image box and capacity cards).
class _OutlinedBox extends StatelessWidget {
  const _OutlinedBox({required this.padding, required this.child, this.color});

  final EdgeInsetsGeometry padding;
  final Widget child;

  /// Fill colour; defaults to `surfaceContainerLowest` (white).
  final Color? color;

  @override
  // The content is clipped to the rounded shape and the border is drawn on
  // top, so an image never covers the border or pokes out of the corners.
  Widget build(BuildContext context) => Container(
    padding: padding,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: color ?? context.colors.surfaceContainerLowest,
      borderRadius: AppRadius.rLg,
    ),
    foregroundDecoration: BoxDecoration(
      borderRadius: AppRadius.rLg,
      border: Border.all(color: context.colors.outlineVariant),
    ),
    child: child,
  );
}

/// "Max N" over "(Passengers)", with the gold icon on a raised white tile.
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _OutlinedBox(
      color: colors.surfaceContainer,
      padding: AppSpacing.allMd,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.l10n.kMaxCount(count),
                  style: context.text.titleLarge,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    context.l10n.kInParentheses(label),
                    maxLines: 1,
                    style: context.text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.hGapSm,
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLowest,
              borderRadius: AppRadius.rSm,
              boxShadow: AppElevation.shadows(
                AppElevation.level1,
                colors.shadow,
              ),
            ),
            child: Padding(
              padding: AppSpacing.allXs,
              child: UniversalImage(
                path: icon,
                width: AppSizes.iconSm,
                height: AppSizes.iconSm,
                semanticLabel: label,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold tick badge + perk line.
class _Perk extends StatelessWidget {
  const _Perk(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      UniversalImage(
        path: Assets.svgs.tick.path,
        width: AppSizes.iconSm,
        height: AppSizes.iconSm,
      ),
      AppSpacing.hGapSm,
      Expanded(child: Text(label, style: context.text.bodyLarge)),
    ],
  );
}
