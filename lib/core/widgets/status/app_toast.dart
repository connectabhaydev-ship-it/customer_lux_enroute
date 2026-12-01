import 'package:flutter/material.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../universal_image.dart';

/// The app's toast (shown by `ToastAlertService`, never built directly by
/// screens): a white outlined card (up to [AppSizes.toastMaxWidth] wide)
/// with a rounded [tone]-coloured bar on the start side, a bold title, an optional gray
/// message and a small ✕.
///
/// Interactive:
/// - swipe sideways (or tap ✕) to dismiss;
/// - press and hold to pause the countdown, release to resume;
/// - closes itself when the countdown ends ([onDismiss]).
///
/// Screen readers announce it (live region).
class AppToast extends StatefulWidget {
  const AppToast({
    required this.message,
    required this.tone,
    required this.duration,
    required this.onDismiss,
    required this.dismissibleKey,
    this.title,
    super.key = CommonWidgetKeys.toast,
  });

  final String message;
  final String? title;
  final AppTone tone;

  /// How long the toast stays (the countdown).
  final Duration duration;

  /// Removes the toast. `true` = play the exit animation (✕ or countdown
  /// end); `false` = it was already swiped away.
  final ValueChanged<bool> onDismiss;

  /// Unique per shown toast, for the swipe-to-dismiss.
  final Key dismissibleKey;

  @override
  State<AppToast> createState() => _AppToastState();
}

class _AppToastState extends State<AppToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _countdown;

  @override
  void initState() {
    super.initState();
    _countdown = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _dismiss();
      })
      ..forward();
  }

  bool _dismissed = false;

  void _dismiss({bool animate = true}) {
    if (_dismissed) return;
    _dismissed = true;
    _countdown.stop();
    widget.onDismiss(animate);
  }

  void _pause() => _countdown.stop();

  void _resume() {
    if (!_dismissed) _countdown.forward();
  }

  @override
  void dispose() {
    _countdown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = widget.tone.color(colors);
    final title = widget.title;

    return Semantics(
      liveRegion: true,
      child: Dismissible(
        key: widget.dismissibleKey,
        onDismissed: (_) => _dismiss(animate: false),
        // Hold to pause (Listener: pointer down/up only, no tap handling).
        child: Listener(
          onPointerDown: (_) => _pause(),
          onPointerUp: (_) => _resume(),
          onPointerCancel: (_) => _resume(),
          child: Align(
            child: Container(
              margin: AppSpacing.hMd,
              constraints: const BoxConstraints(
                maxWidth: AppSizes.toastMaxWidth,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.rMd,
                border: Border.all(
                  color: colors.outlineVariant,
                  width: AppSizes.borderHairline,
                ),
                boxShadow: AppElevation.shadows(
                  AppElevation.level3,
                  colors.shadow,
                ),
              ),
              padding: AppSpacing.toast,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Tone bar: rounded, as tall as the text.
                    Container(
                      width: AppSizes.toastEdge,
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: AppRadius.rFull,
                      ),
                    ),
                    AppSpacing.hGapMd,
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title ?? widget.message,
                            key: CommonWidgetKeys.toastTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          if (title != null) ...[
                            AppSpacing.vGapXxs,
                            Text(
                              widget.message,
                              key: CommonWidgetKeys.toastMessage,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    AppSpacing.hGapSm,
                    Center(
                      child: IconButton(
                        key: CommonWidgetKeys.toastCloseButton,
                        onPressed: _dismiss,
                        style: IconButton.styleFrom(
                          minimumSize: AppSizes.toastCloseSize,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        icon: UniversalImage(
                          path: Assets.svgs.cross.path,
                          width: AppSizes.iconXs,
                          height: AppSizes.iconXs,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
