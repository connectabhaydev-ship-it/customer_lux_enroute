import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// The "No Saved Cards" empty state (illustration, title, message, add
/// button), one look on Payment and Ride Summary.
///
/// [inline] fits it inside an already padded screen section (smaller
/// illustration, secondary button so the screen's own primary button stays
/// the main action). With [onRetry] it shows the "couldn't load" variant
/// with a Retry button instead.
class NoSavedCards extends StatelessWidget {
  const NoSavedCards({
    required this.onAdd,
    required this.buttonKey,
    this.onRetry,
    this.inline = false,
    this.physics,
    super.key,
  });

  final VoidCallback onAdd;

  /// Retries a failed card list load; null when the list simply is empty.
  final VoidCallback? onRetry;

  /// Key of the add / retry button (per screen, Appium).
  final Key buttonKey;
  final bool inline;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final retry = onRetry;
    final label = retry == null ? l10n.kAddYourCard : l10n.kRetry;
    final onPressed = retry ?? onAdd;
    return AppEmptyState(
      physics: physics,
      image: UniversalImage(path: Assets.images.noSavedCards.path),
      imageSize: inline
          ? AppSizes.dialogIllustration
          : AppSizes.emptyStateImage,
      padding: inline ? AppSpacing.vMd : AppSpacing.screen,
      actionGap: inline ? AppSpacing.lg : AppSpacing.xxxl,
      title: retry == null ? l10n.kNoSavedCards : l10n.kCardsLoadFailed,
      message: retry == null ? l10n.kNoSavedCardsMessage : null,
      action: inline
          ? AppButton.secondary(
              key: buttonKey,
              label: label,
              onPressed: onPressed,
            )
          : AppButton.primary(
              key: buttonKey,
              label: label,
              onPressed: onPressed,
            ),
    );
  }
}
