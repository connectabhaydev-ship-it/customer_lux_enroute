import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// Pinned dark title bar of the Profile tab (design: Profile tab). Draws
/// behind the status bar. The photo is in [ProfileAvatarBand], which scrolls
/// with the menu and slides under this bar (same colour), so the photo never
/// floats over the menu.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.inverseSurface,
      child: Column(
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
        ],
      ),
    );
  }
}

/// The end of the dark header, with the profile photo centred over its
/// bottom edge. First item of the Profile tab's scroll view, right under
/// [ProfileHeader].
class ProfileAvatarBand extends StatelessWidget {
  const ProfileAvatarBand({this.imageUrl, super.key});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Dark space above the photo, then the header edge cuts it in half.
    const gap = AppSpacing.lg;
    // Photo plus its white ring, which sits outside the photo.
    const ringed = AppSizes.avatarProfile + AppSizes.borderThick * 2;
    return SizedBox(
      height: gap + ringed,
      child: Stack(
        children: [
          // The dark area ends behind the photo.
          PositionedDirectional(
            top: AppSpacing.none,
            start: AppSpacing.none,
            end: AppSpacing.none,
            bottom: ringed / 2,
            child: DecoratedBox(
              decoration: BoxDecoration(color: colors.inverseSurface),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: DecoratedBox(
              key: ProfileWidgetKeys.avatarImage,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.surface,
                  width: AppSizes.borderThick,
                ),
              ),
              // A border paints behind the child: pad so the ring shows.
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.borderThick),
                child: AppAvatar(
                  imageUrl: imageUrl,
                  size: AppSizes.avatarProfile,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
