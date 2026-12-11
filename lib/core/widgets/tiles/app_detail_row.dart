import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../status/app_tone_badge.dart';

/// A read-only "label · value" line: grey label on the start, the value
/// on the end (Ride Summary trip details). The value uses all the space the
/// label leaves free and wraps only when that is full. An optional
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
    final labelStyle = text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final noteStyle = text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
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
                Text(label, style: labelStyle),
                if (note case final note?) Text(note, style: noteStyle),
              ],
            ),
          ),
          AppSpacing.hGapMd,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: _valueMaxWidth(
                context,
                constraints.maxWidth,
                labelStyle,
                noteStyle,
              ),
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

  /// The space left beside the label (and note) on one line, but never less
  /// than the minimum share, so a long label can't squeeze the value out.
  double _valueMaxWidth(
    BuildContext context,
    double rowWidth,
    TextStyle? labelStyle,
    TextStyle? noteStyle,
  ) {
    final note = this.note;
    final labelWidth = math.max(
      _lineWidth(context, label, labelStyle),
      note == null ? 0.0 : _lineWidth(context, note, noteStyle),
    );
    return math.max(
      rowWidth - labelWidth - AppSpacing.md,
      rowWidth * AppSizes.detailRowValueMinFraction,
    );
  }

  static double _lineWidth(
    BuildContext context,
    String value,
    TextStyle? style,
  ) {
    var effective = DefaultTextStyle.of(context).style.merge(style);
    // `Text` applies the system's bold text by itself; a painter doesn't.
    if (MediaQuery.boldTextOf(context)) {
      effective = effective.copyWith(fontWeight: FontWeight.bold);
    }
    final painter = TextPainter(
      text: TextSpan(text: value, style: effective),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }
}
