import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// Dark header with the centred title and the profile photo overlapping its
/// bottom edge (design: Profile tab). Draws behind the status bar.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({required this.title, this.imageUrl, super.key});

  final String title;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const ringed = AppSizes.avatarProfile + AppSizes.borderThick * 2;
    return Stack(
      children: [
        // The dark area ends behind the photo.
        PositionedDirectional(
          top: AppSpacing.none,
          start: AppSpacing.none,
          end: AppSpacing.none,
          bottom: ringed - AppSizes.profileAvatarOverlap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.inverseSurface,
              borderRadius: const BorderRadius.vertical(
                bottom: AppRadius.radiusXl,
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: MediaQuery.paddingOf(context).top),
            // A minimum, so the title isn't cut off at very large text.
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.tabAppBarHeight,
              ),
              child: Center(
                heightFactor: 1,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(
                    color: colors.onInverseSurface,
                  ),
                ),
              ),
            ),
            Container(
              height: ringed,
              alignment: AlignmentDirectional.topStart,
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.screenHorizontal,
              ),
              child: DecoratedBox(
                key: ProfileWidgetKeys.avatarImage,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.surface,
                    width: AppSizes.borderThick,
                  ),
                ),
                child: AppAvatar(
                  imageUrl: imageUrl,
                  size: AppSizes.avatarProfile,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
