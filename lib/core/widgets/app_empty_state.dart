import 'package:flutter/material.dart';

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
    super.key,
  });

  /// A provided illustration (sized to [AppSizes.emptyStateImage]).
  final Widget? image;
  final String title;
  final String? message;

  /// Optional button under the text, e.g. an [AppButton].
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: AppSpacing.screen,
      child: EntranceAnimation(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (image != null) ...[
              SizedBox.square(
                dimension: AppSizes.emptyStateImage,
                child: image,
              ),
              AppSpacing.vGapXs,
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
            if (action != null) ...[AppSpacing.vGapXxxl, action!],
          ],
        ),
      ),
    ),
  );
}
