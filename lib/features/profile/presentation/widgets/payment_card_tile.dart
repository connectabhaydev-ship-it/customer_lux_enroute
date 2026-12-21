import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/widgets/widgets.dart';

/// A payment card row: scheme logo, title, masked number and an optional
/// trailing widget (radio, ⋮). The one look for cards on Payment, Ride
/// Summary, Retry Tip and Trip Details.
class PaymentCardTile extends StatelessWidget {
  const PaymentCardTile({
    required this.scheme,
    required this.title,
    this.subtitle,
    this.titleBadge,
    this.trailing,
    this.borderRadius,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final CardScheme scheme;
  final String title;
  final String? subtitle;
  final Widget? titleBadge;
  final Widget? trailing;

  /// Null = the card tile's default corners.
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => AppTile(
    shape: AppTileShape.card,
    borderRadius: borderRadius,
    padding: AppTile.compactPadding,
    leadingSize: AppSizes.menuIconBoxSm,
    // The logo is its own card shape, so it fills the slot with no icon box.
    leading: UniversalImage(
      path: scheme.logoPath,
      width: AppSizes.menuIconBoxSm,
      fit: BoxFit.contain,
    ),
    title: title,
    titleBadge: titleBadge,
    subtitle: subtitle,
    trailing: trailing,
    onTap: onTap,
    onLongPress: onLongPress,
  );
}
