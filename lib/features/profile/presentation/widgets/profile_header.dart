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
    final top = MediaQuery.paddingOf(context).top;
    const ringed = AppSizes.avatarProfile + AppSizes.borderThick * 2;
    final darkHeight =
        top + AppSizes.tabAppBarHeight + AppSizes.profileAvatarOverlap;
    return SizedBox(
      height: top + AppSizes.tabAppBarHeight + ringed,
      child: Stack(
        children: [
          Container(
            height: darkHeight,
            decoration: BoxDecoration(
              color: colors.inverseSurface,
              borderRadius: const BorderRadius.vertical(
                bottom: AppRadius.radiusXl,
              ),
            ),
          ),
          PositionedDirectional(
            top: top,
            start: AppSpacing.none,
            end: AppSpacing.none,
            height: AppSizes.tabAppBarHeight,
            child: Center(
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
          PositionedDirectional(
            top: top + AppSizes.tabAppBarHeight,
            start: AppSpacing.screenHorizontal,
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
    );
  }
}
