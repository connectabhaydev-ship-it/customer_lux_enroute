import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/domain/entities/user_entity.dart';

/// Pinned dark header of the Profile tab: the centred title, then the photo
/// with the name and email beside it (same as the driver app's Settings tab).
/// Draws behind the status bar.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({required this.title, this.user, super.key});

  final String title;
  final UserEntity? user;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = user?.fullName.trim() ?? '';
    final email = user?.email.trim() ?? '';
    // An Apple "Hide My Email" relay address means nothing to the rider:
    // show their verified phone number instead.
    final contact = email.isAppleRelayEmail ? user?.phone?.trim() ?? '' : email;
    return ColoredBox(
      color: colors.inverseSurface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: AppSpacing.screen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              Row(
                children: [
                  AppAvatar(
                    key: ProfileWidgetKeys.avatarImage,
                    size: AppSizes.avatarLg,
                    imageUrl: user?.profilePic,
                  ),
                  AppSpacing.hGapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WordFitText(
                          name.isEmpty ? AppStrings.emptyValue : name,
                          key: ProfileWidgetKeys.nameText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.headlineSmall?.copyWith(
                            color: colors.onInverseSurface,
                          ),
                        ),
                        if (contact.isNotEmpty) ...[
                          AppSpacing.vGapXs,
                          Text(
                            contact,
                            key: ProfileWidgetKeys.emailText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyLarge?.copyWith(
                              color: colors.onInverseSurface.withValues(
                                alpha: AppOpacity.mediumEmphasis,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vGapLg,
            ],
          ),
        ),
      ),
    );
  }
}
