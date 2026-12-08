import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';

/// Light-gray rounded box with a hairline border that groups trip content
/// (design: trip card, trip details date / vehicle / route boxes). [color]
/// overrides the fill (white receipt card).
class TripSection extends StatelessWidget {
  const TripSection({
    required this.child,
    this.padding = AppSpacing.card,
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Null = light gray.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? colors.surfaceContainerHighest,
        borderRadius: AppRadius.tripCard,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: child,
    );
  }
}
