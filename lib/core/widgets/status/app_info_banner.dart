import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Tinted box with a coloured title and a message (design: yellow
/// "Driver assignment pending — Your request is received …").
class AppInfoBanner extends StatelessWidget {
  const AppInfoBanner({
    required this.title,
    this.message,
    this.tone = AppTone.warning,
    this.padding = AppSpacing.card,
    this.borderRadius = AppRadius.card,
    super.key,
  });

  final String title;
  final String? message;
  final AppTone tone;

  /// Inner padding; pass the field padding to line text up with fields.
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = tone.color(colors);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color.withValues(alpha: AppOpacity.hover),
        borderRadius: borderRadius,
        border: Border.all(color: color, width: AppSizes.borderThin),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.labelLarge?.copyWith(color: color)),
          if (message != null) ...[
            AppSpacing.vGapXs,
            Text(
              message!,
              style: context.text.bodyMedium?.copyWith(color: colors.onSurface),
            ),
          ],
        ],
      ),
    );
  }
}
