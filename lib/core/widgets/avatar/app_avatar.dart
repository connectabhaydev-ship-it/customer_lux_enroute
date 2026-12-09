import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';
import '../universal_image.dart';
import 'avatar_edit_badge.dart';

/// Circular profile photo (design: profile header, personal details) with a
/// person icon when there's no photo, and an optional [badge] at the
/// bottom-right (e.g. the edit-photo button).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    this.imageUrl,
    this.size = AppSizes.avatarXl,
    this.badge,
    this.onTap,
    this.onEdit,
    super.key,
  });

  final String? imageUrl;
  final double size;

  /// Small widget over the bottom-right edge (a provided icon in a circle).
  final Widget? badge;
  final VoidCallback? onTap;

  /// Shows the edit-photo badge (provided `profile_image_edit` icon) and
  /// calls this on tap. Ignored when [badge] is given.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final url = imageUrl;
    final photo = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: url == null || url.isEmpty
            ? ColoredBox(
                color: colors.surfaceContainerHighest,
                child: Center(
                  child: SizedBox.square(
                    dimension: size / 2,
                    child: UniversalImage(
                      path: Assets.svgs.person.path,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            : UniversalImage.network(url, width: size, height: size),
      ),
    );
    final onEdit = this.onEdit;
    final effectiveBadge =
        badge ?? (onEdit == null ? null : AvatarEditBadge(onTap: onEdit));
    final avatar = effectiveBadge == null
        ? photo
        : Stack(
            clipBehavior: Clip.none,
            children: [
              photo,
              PositionedDirectional(
                bottom: AppSpacing.none,
                end: AppSpacing.none,
                child: effectiveBadge,
              ),
            ],
          );
    return onTap == null
        ? avatar
        : PressableContainer(onTap: onTap, child: avatar);
  }
}
