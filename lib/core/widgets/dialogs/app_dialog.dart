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
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.icon,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.tone = AppDialogTone.destructive,
    this.ringedIcon = true,
    super.key,
  });

  /// A provided asset widget; tinted to the tone.
  final Widget icon;
  final String title;
  final String message;
  final String confirmLabel;

  /// Optional red text action under the button ("Cancel").
  final String? cancelLabel;
  final AppDialogTone tone;

  /// Inner ring around the icon (Cancel Ride, Delete Account) or a single
  /// circle (Logout).
  final bool ringedIcon;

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
    final result = await showDialog<bool>(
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
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    void close(bool value) => Navigator.of(context).pop(value);

    return Dialog(
      key: CommonWidgetKeys.dialog,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xxl,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Badge(icon: icon, tone: tone, ringed: ringedIcon),
                AppSpacing.vGapLg,
                Text(
                  title,
                  key: CommonWidgetKeys.dialogTitle,
                  textAlign: TextAlign.center,
                  style: context.text.headlineSmall,
                ),
                AppSpacing.vGapSm,
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                AppSpacing.vGapLg,
                AppButton(
                  key: CommonWidgetKeys.dialogConfirmButton,
                  label: confirmLabel,
                  variant: tone == AppDialogTone.destructive
                      ? AppButtonVariant.destructive
                      : AppButtonVariant.primary,
                  onPressed: () => close(true),
                ),
                if (cancelLabel != null) ...[
                  AppSpacing.vGapSm,
                  PressableContainer(
                    key: CommonWidgetKeys.dialogCancelButton,
                    onTap: () => close(false),
                    child: Padding(
                      padding: AppSpacing.vSm,
                      child: Text(
                        cancelLabel!,
                        style: context.text.labelLarge?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          PositionedDirectional(
            top: AppSpacing.md,
            end: AppSpacing.md,
            child: AppCircleButton.close(onTap: () => close(false)),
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
      dimension: ringed ? AppSizes.iconMd : AppSizes.iconLg,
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
