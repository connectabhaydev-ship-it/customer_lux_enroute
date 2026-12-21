import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';
import '../motion/motion.dart';

/// Centered illustration, title, message and optional action. Sizes and
/// gaps follow the design (image box 240, image→title 4, title→message 12,
/// message→action 48).
/// (design: "No upcoming rides — Plan your next trip …").
///
/// ```dart
/// AppEmptyState(
///   image: UniversalImage(path: Assets.images.noHistory.path),
///   title: l10n.kNoUpcomingRides,
///   message: l10n.kNoUpcomingRidesMessage,
/// )
/// ```
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    this.image,
    this.message,
    this.action,
    this.physics,
    this.imageSize = AppSizes.emptyStateImage,
    this.imageGap = AppSpacing.xs,
    this.padding = AppSpacing.screen,
    this.actionGap = AppSpacing.xxxl,
    super.key,
  });

  /// A provided illustration (sized to [imageSize]).
  final Widget? image;

  /// Side of the square box the [image] is laid out in.
  final double imageSize;

  /// Gap between the [image] and the title.
  final double imageGap;
  final String title;
  final String? message;

  /// Space around the content; a screen's padding by default. Inline in an
  /// already padded screen, pass a vertical-only padding.
  final EdgeInsetsGeometry padding;

  /// Gap between the message and the [action].
  final double actionGap;

  /// Optional button under the text, e.g. an [AppButton].
  final Widget? action;

  /// Pass [AlwaysScrollableScrollPhysics] under a pull to refresh, so the
  /// empty state can be pulled even when it fits the screen.
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Fills the available height (content centred) so the whole area can be
    // dragged; falls back to the content's own height when unbounded.
    builder: (context, constraints) => SingleChildScrollView(
      physics: physics,
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: constraints.hasBoundedHeight
              ? (constraints.maxHeight - padding.vertical).clamp(
                  0,
                  double.infinity,
                )
              : 0,
        ),
        child: Center(child: _content(context)),
      ),
    ),
  );

  Widget _content(BuildContext context) => EntranceAnimation(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (image != null) ...[
          SizedBox.square(dimension: imageSize, child: image),
          SizedBox(height: imageGap),
        ],
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.text.headlineSmall,
        ),
        if (message != null) ...[
          AppSpacing.vGapSmd,
          Text(
            message!,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
        if (action != null) ...[SizedBox(height: actionGap), action!],
      ],
    ),
  );
}
