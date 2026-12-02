import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../buttons/app_button.dart';
import '../buttons/app_circle_button.dart';
import '../pressable_container.dart';

/// Colour family of the dialog's icon badge and main button.
enum AppDialogTone {
  /// Red badge + red button: cancel ride, logout.
  destructive,

  /// Gray badge + black button: delete account, neutral confirmations.
  neutral,
}

/// Which button closed a [AppDialog.choose] dialog.
enum AppDialogResult {
  /// The main (filled) button.
  confirm,

  /// The second (outlined) button.
  secondary,
}

/// The app's confirmation dialog (design: Cancel Ride, Delete Account, Logout):
/// close ✕ top-right, icon badge, title, message, main button and an optional
/// red text action.
///
/// ```dart
/// final confirmed = await AppDialog.show(
///   context,
///   icon: Assets.svgs.cross.svg(),
///   title: l10n.kCancelRide,
///   message: l10n.kCancelRideMessage,
///   confirmLabel: l10n.kYesCancel,
/// );
/// if (confirmed) bloc.add(const CancelRide());
/// ```
/// Returns `true` for the main action, `false` for cancel, close or tapping
/// outside. Outside a widget, use `getIt<BaseDialogService>().confirm(...)`.
///
/// Two choices (e.g. camera / gallery): [AppDialog.choose] adds a second
/// button and returns the [AppDialogResult], or null when dismissed.
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.title,
    required this.confirmLabel,
    this.icon,
    this.message,
    this.secondaryLabel,
    this.cancelLabel,
    this.tone = AppDialogTone.destructive,
    this.ringedIcon = true,
    this.confirmKey = CommonWidgetKeys.dialogConfirmButton,
    this.secondaryKey = CommonWidgetKeys.dialogSecondaryButton,
    super.key,
  });

  /// A provided asset widget, tinted to the tone. No badge when null.
  final Widget? icon;
  final String title;
  final String? message;
  final String confirmLabel;

  /// Optional second button under the main one ([AppDialogResult.secondary]).
  final String? secondaryLabel;

  /// Optional red text action under the button ("Cancel").
  final String? cancelLabel;
  final AppDialogTone tone;

  /// Inner ring around the icon (Cancel Ride, Delete Account) or a single
  /// circle (Logout).
  final bool ringedIcon;

  /// Appium keys of the two buttons; callers with their own keys pass them.
  final Key confirmKey;
  final Key secondaryKey;

  static Future<bool> show(
    BuildContext context, {
    required Widget icon,
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
    AppDialogTone tone = AppDialogTone.destructive,
    bool ringedIcon = true,
  }) async {
    final result = await showDialog<AppDialogResult>(
      context: context,
      builder: (_) => AppDialog(
        icon: icon,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        tone: tone,
        ringedIcon: ringedIcon,
      ),
    );
    return result == AppDialogResult.confirm;
  }

  /// Shows the dialog with two buttons; returns the one tapped, or null for
  /// close, cancel or tapping outside. [key] goes on the dialog root.
  static Future<AppDialogResult?> choose(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    required String secondaryLabel,
    Widget? icon,
    String? message,
    AppDialogTone tone = AppDialogTone.neutral,
    Key confirmKey = CommonWidgetKeys.dialogConfirmButton,
    Key secondaryKey = CommonWidgetKeys.dialogSecondaryButton,
    Key? key,
  }) => showDialog<AppDialogResult>(
    context: context,
    builder: (_) => AppDialog(
      key: key,
      icon: icon,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      secondaryLabel: secondaryLabel,
      tone: tone,
      confirmKey: confirmKey,
      secondaryKey: secondaryKey,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    void close([AppDialogResult? result]) => Navigator.of(context).pop(result);

    return AppDialogFrame(
      title: title,
      message: message,
      icon: icon == null
          ? null
          : _Badge(icon: icon!, tone: tone, ringed: ringedIcon),
      onClose: close,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            key: confirmKey,
            label: confirmLabel,
            variant: tone == AppDialogTone.destructive
                ? AppButtonVariant.destructive
                : AppButtonVariant.primary,
            onPressed: () => close(AppDialogResult.confirm),
          ),
          if (secondaryLabel case final secondary?) ...[
            AppSpacing.vGapSm,
            AppButton(
              key: secondaryKey,
              label: secondary,
              variant: AppButtonVariant.secondary,
              onPressed: () => close(AppDialogResult.secondary),
            ),
          ],
          if (cancelLabel case final cancel?) ...[
            AppSpacing.vGapSm,
            Center(
              child: PressableContainer(
                key: CommonWidgetKeys.dialogCancelButton,
                onTap: close,
                child: Padding(
                  padding: AppSpacing.vSm,
                  child: Text(
                    cancel,
                    style: context.text.labelLarge?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The app dialog's shell: close ✕ top-right, optional [icon] badge, title,
/// message and any [child] below (buttons, a form …). [AppDialog] builds on
/// it; dialogs with their own content (e.g. a form) use it directly.
/// Scrolls when the keyboard leaves too little room.
class AppDialogFrame extends StatelessWidget {
  const AppDialogFrame({
    required this.title,
    required this.child,
    this.message,
    this.icon,
    this.onClose,
    this.closeKey,
    super.key,
  });

  final String title;
  final String? message;

  /// Badge above the title (already styled). None when null.
  final Widget? icon;
  final Widget child;

  /// Close ✕ action; pops the dialog when null.
  final VoidCallback? onClose;

  /// Appium key of the close button (shared close key when null).
  final Key? closeKey;

  /// Extra side inset that keeps a badge-less title clear of the close ✕
  /// (button width + its edge gap, minus the content padding).
  static const double _closeInset =
      AppSizes.circleButton + AppSpacing.md - AppSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final message = this.message;
    return Dialog(
      key: CommonWidgetKeys.dialog,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xxl,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (icon != null) ...[Center(child: icon), AppSpacing.vGapLg],
                // Without a badge the title shares the close ✕ row: inset it
                // on both sides (stays centred) so it wraps before the ✕.
                Padding(
                  padding: icon == null
                      ? const EdgeInsets.symmetric(horizontal: _closeInset)
                      : EdgeInsets.zero,
                  child: Text(
                    title,
                    key: CommonWidgetKeys.dialogTitle,
                    textAlign: TextAlign.center,
                    style: context.text.headlineSmall,
                  ),
                ),
                if (message != null) ...[
                  AppSpacing.vGapSm,
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                AppSpacing.vGapLg,
                child,
              ],
            ),
          ),
          PositionedDirectional(
            top: AppSpacing.md,
            end: AppSpacing.md,
            child: AppCircleButton.close(
              key: closeKey,
              onTap: onClose ?? () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon in a tinted circle, optionally with an inner ring.
class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.tone, required this.ringed});

  final Widget icon;
  final AppDialogTone tone;
  final bool ringed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = tone == AppDialogTone.destructive
        ? colors.error
        : colors.onSurface;
    final iconColor = tone == AppDialogTone.destructive
        ? colors.error
        : colors.onSurface;
    final tintedIcon = SizedBox.square(
      dimension: ringed ? AppSizes.iconXs : AppSizes.iconLg,
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
        child: icon,
      ),
    );
    return Container(
      width: AppSizes.dialogBadge,
      height: AppSizes.dialogBadge,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: base.withValues(alpha: AppOpacity.dragged),
      ),
      child: ringed
          ? Container(
              width: AppSizes.dialogBadgeInner,
              height: AppSizes.dialogBadgeInner,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: base.withValues(alpha: AppOpacity.disabledContent),
              ),
              child: tintedIcon,
            )
          : tintedIcon,
    );
  }
}
