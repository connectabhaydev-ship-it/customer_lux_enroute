import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../common_divider.dart';

/// One stop of [RouteStops].
@immutable
class RouteStop {
  const RouteStop({required this.caption, required this.address});

  /// Small gray caption ("PICKUP", "DROP-OFF") from l10n.
  final String caption;
  final String address;
}

/// Vertical route (design: trip cards, details, confirmation): the first stop
/// has a yellow dot, the others black, joined by a dashed yellow line.
class RouteStops extends StatelessWidget {
  const RouteStops({
    required this.stops,
    this.onDark = false,
    this.accentCaptions = false,
    this.divided = false,
    super.key,
  });

  final List<RouteStop> stops;

  /// White text / dots for the dark confirmation screen.
  final bool onDark;

  /// Yellow captions (design: trip history cards).
  final bool accentCaptions;

  /// A divider under every stop but the last (design: trip history cards).
  final bool divided;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, stop) in stops.indexed)
        _StopRow(
          stop: stop,
          isFirst: i == 0,
          isLast: i == stops.length - 1,
          onDark: onDark,
          accentCaption: accentCaptions,
          divided: divided,
        ),
    ],
  );
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.isFirst,
    required this.isLast,
    required this.onDark,
    required this.accentCaption,
    required this.divided,
  });

  final RouteStop stop;
  final bool isFirst;
  final bool isLast;
  final bool onDark;
  final bool accentCaption;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textColor = onDark ? colors.onInverseSurface : colors.onSurface;
    final dotColor = isFirst
        ? colors.tertiary
        : (onDark ? colors.onInverseSurface : colors.primary);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSizes.iconMd,
            child: Column(
              children: [
                AppSpacing.vGapXs,
                Container(
                  width: AppSizes.routeDot,
                  height: AppSizes.routeDot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: CustomPaint(
                      size: const Size.fromWidth(AppSizes.routeLine),
                      painter: _DashedLinePainter(colors.tertiary),
                    ),
                  ),
              ],
            ),
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? AppSpacing.none : AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.caption,
                    style: context.text.bodySmall?.copyWith(
                      color: accentCaption
                          ? colors.tertiary
                          : (onDark
                                ? colors.onInverseSurface
                                : colors.onSurfaceVariant),
                    ),
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    stop.address,
                    style: context.text.bodyMedium?.copyWith(color: textColor),
                  ),
                  if (divided && !isLast) ...[
                    AppSpacing.vGapSm,
                    const CommonDivider(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical dashed line filling its height.
class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = AppSizes.routeLine;
    final x = size.width / 2;
    for (
      var y = 0.0;
      y < size.height;
      y += AppSizes.routeDash + AppSizes.routeDashGap
    ) {
      final end = (y + AppSizes.routeDash).clamp(0.0, size.height);
      canvas.drawLine(Offset(x, y), Offset(x, end), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
