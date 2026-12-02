import 'package:flutter/material.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../universal_image.dart';

/// The app's toast (shown by `ToastAlertService`, never built directly by
/// screens): a full-width card tinted with the [tone] colour (faint fill,
/// soft tone border), a bold title, an optional gray message and a small ✕.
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
          child: Container(
            margin: AppSpacing.hMd,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                accent.withValues(alpha: AppOpacity.toneContainer),
                colors.surface,
              ),
              borderRadius: AppRadius.rMd,
              border: Border.all(
                color: accent.withValues(alpha: AppOpacity.toneBorder),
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
                  // Quiet ✕ in the top corner, level with the title.
                  Align(
                    alignment: AlignmentDirectional.topCenter,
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
                        width: AppSizes.toastCloseGlyph,
                        height: AppSizes.toastCloseGlyph,
                        color: colors.onSurfaceVariant.withValues(
                          alpha: AppOpacity.mediumEmphasis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
