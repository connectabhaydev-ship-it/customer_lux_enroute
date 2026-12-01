import 'package:flutter/material.dart';

/// Scales its [child] down slightly while pressed, then calls [onTap].
class PressableContainer extends StatefulWidget {
  const PressableContainer({
    required this.child,
    required this.onTap,
    this.pressedScale = 0.95,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<PressableContainer> createState() => _PressableContainerState();
}

class _PressableContainerState extends State<PressableContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 100),
  );
  late final Animation<double> _scale =
      Tween<double>(begin: 1, end: widget.pressedScale).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.easeOut,
          reverseCurve: Curves.easeOutBack,
        ),
      );

  bool get _enabled => widget.onTap != null;

  Future<void> _onTapUp(TapUpDetails _) async {
    widget.onTap?.call();
    // Keep the pressed state visible briefly even on a quick tap.
    await _controller.forward();
    if (mounted) await _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _enabled ? (_) => _controller.forward() : null,
      onTapUp: _enabled ? _onTapUp : null,
      onTapCancel: _enabled ? _controller.reverse : null,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
