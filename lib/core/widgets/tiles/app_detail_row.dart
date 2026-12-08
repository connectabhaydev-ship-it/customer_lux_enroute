import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../status/app_tone_badge.dart';

/// A read-only "label · value" line: grey label on the start, the value
/// on the end (Ride Summary trip details). Long values wrap. An optional
/// [note] shows in small text under the label. With a [valueTone] the
/// value shows as an [AppToneBadge] (statuses).
class AppDetailRow extends StatelessWidget {
  const AppDetailRow({
    required this.label,
    required this.value,
    this.note,
    this.valueTone,
    super.key,
  });

  final String label;
  final String value;
  final String? note;
  final AppTone? valueTone;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    // The value takes only the width it needs (up to a cap, then wraps);
    // the label gets the rest.
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        // A badge is taller than a line of text: centre it on the label.
        crossAxisAlignment: valueTone == null
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (note case final note?)
                  Text(
                    note,
                    style: text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          AppSpacing.hGapMd,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth:
                  constraints.maxWidth * AppSizes.detailRowValueMaxFraction,
            ),
            child: switch (valueTone) {
              final tone? => AppToneBadge(label: value, tone: tone),
              null => Text(
                value,
                textAlign: TextAlign.end,
                style: text.labelLarge,
              ),
            },
          ),
        ],
      ),
    );
  }
}
