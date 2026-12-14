import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../status/app_tone_badge.dart';
import '../universal_image.dart';
import 'app_avatar.dart';

/// A person on a ride (the driver on Active Ride): photo, name, average
/// rating and an optional [details] line (vehicle and plate), with
/// [actions] (call / chat) at the end.
class AppPersonHeader extends StatelessWidget {
  const AppPersonHeader({
    this.name,
    this.imageUrl,
    this.rating,
    this.details,
    this.actions = const [],
    super.key,
  });

  final String? name;
  final String? imageUrl;

  /// Average rating; hidden when null or 0 (not rated yet).
  final num? rating;

  /// A line under the name, e.g. "Mercedes S-Class · AB12 CDE".
  final String? details;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final rating = this.rating;
    final details = this.details;
    return Row(
      children: [
        AppAvatar(imageUrl: imageUrl, size: AppSizes.avatarLg),
        AppSpacing.hGapSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name ?? AppStrings.emptyValue,
                style: text.labelLarge?.copyWith(fontWeight: AppFonts.semiBold),
                textHeightBehavior: AppTextStyles.trimOuterLeading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (details != null && details.isNotEmpty) ...[
                // The name's font keeps descender room below it, so a smaller
                // gap here reads the same as the gap above the rating.
                AppSpacing.vGapXxs,
                Text(
                  details,
                  style: text.bodySmall?.copyWith(
                    // Ellipsis clips to the line: 100% would crop the glyphs.
                    height: AppTextStyles.captionMediumLineHeight,
                    color: context.colors.onSurfaceVariant,
                  ),
                  textHeightBehavior: AppTextStyles.trimOuterLeading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (rating != null && rating > 0) ...[
                AppSpacing.vGapXs,
                AppToneBadge(
                  label: rating.toStringAsFixed(1),
                  tone: AppTone.inverse,
                  filled: true,
                  leading: UniversalImage(
                    path: Assets.svgs.star.path,
                    width: AppSizes.iconXxs,
                    height: AppSizes.iconXxs,
                    color: AppTone.inverse.onColor(context.colors),
                  ),
                ),
              ],
            ],
          ),
        ),
        for (final action in actions) ...[AppSpacing.hGapSm, action],
      ],
    );
  }
}
