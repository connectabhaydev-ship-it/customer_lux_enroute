import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/services/maps_service/place_address.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';

/// "Recent Destinations": drop-offs of booked rides, the address on one
/// line. Long-press asks to remove one ([confirmRemoveRecentDestination]).
/// Nothing shows when [places] is empty. Used by Choose Locations and Home.
class RecentDestinations extends StatelessWidget {
  const RecentDestinations({
    required this.places,
    required this.titleKey,
    required this.tileKey,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final List<PlaceAddress> places;
  final Key titleKey;
  final Key Function(PlaceAddress place) tileKey;
  final ValueChanged<PlaceAddress> onTap;
  final ValueChanged<PlaceAddress> onLongPress;

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.kRecentDestinations,
          key: titleKey,
          style: context.text.titleLarge,
        ),
        AppSpacing.vGapMd,
        for (final place in places) ...[
          AppTile(
            key: tileKey(place),
            leading: UniversalImage(path: Assets.svgs.locationPin.path),
            leadingSize: AppSizes.iconSm,
            title: place.name,
            subtitle: place.address,
            subtitleMaxLines: 1,
            padding: AppTile.compactPadding,
            minHeight: AppSizes.buttonHeight,
            onTap: () => onTap(place),
            onLongPress: () => onLongPress(place),
          ),
          AppSpacing.vGapSm,
        ],
      ],
    );
  }
}

/// The Remove Address dialog; [onRemove] runs on confirm, then the
/// "Address removed" toast shows.
Future<void> confirmRemoveRecentDestination(
  BuildContext context, {
  required Future<void> Function() onRemove,
}) {
  final l10n = context.l10n;
  return AppDialog.show(
    context,
    icon: UniversalImage(path: Assets.svgs.bin.path),
    title: l10n.kRemoveAddressTitle,
    message: l10n.kRemoveAddressMessage,
    confirmLabel: l10n.kRemove,
    cancelLabel: l10n.kCancel,
    onConfirm: () async {
      await onRemove();
      alertService.showSuccessMessage(l10n.kAddressRemoved);
    },
  );
}
