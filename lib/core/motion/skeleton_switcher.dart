import 'package:flutter/widgets.dart';

import '../design_system/tokens/app_motion.dart';

/// Swaps a loading [skeleton] for the real [child] without a flash.
///
/// A plain cross-fade has both sides half transparent midway, so the screen
/// background shines through. Here the new side is fully visible at once,
/// underneath, and only the old one fades out on top of it.
///
/// An `EntranceAnimation` inside skips its entrance once a skeleton was shown:
/// the content replaces its own placeholder instead of fading in from blank.
/// For a widget that is its own skeleton use `skeletonize(loading: …)`.
/// With "reduce motion" on, the change is instant.
class SkeletonSwitcher extends StatefulWidget {
  const SkeletonSwitcher({
    required this.loading,
    required this.skeleton,
    required this.child,
    super.key,
  });

  final bool loading;
  final Widget skeleton;
  final Widget child;

  /// Whether [context] is inside a switcher that has shown its skeleton.
  static bool hasShownSkeleton(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SkeletonSwitcherScope>()?.shown ??
      false;

  @override
  State<SkeletonSwitcher> createState() => _SkeletonSwitcherState();
}

class _SkeletonSwitcherState extends State<SkeletonSwitcher> {
  late bool _shown = widget.loading;

  @override
  void didUpdateWidget(SkeletonSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    _shown = _shown || widget.loading;
  }

  @override
  Widget build(BuildContext context) => _SkeletonSwitcherScope(
    shown: _shown,
    child: AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.normal,
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: _OutgoingFade(animation), child: child),
      // The old side on top; same constraints as without the switcher.
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        fit: StackFit.passthrough,
        children: [?current, ...previous],
      ),
      child: KeyedSubtree(
        key: ValueKey<bool>(widget.loading),
        child: widget.loading ? widget.skeleton : widget.child,
      ),
    ),
  );
}

class _SkeletonSwitcherScope extends InheritedWidget {
  const _SkeletonSwitcherScope({required this.shown, required super.child});

  final bool shown;

  @override
  bool updateShouldNotify(_SkeletonSwitcherScope oldWidget) =>
      shown != oldWidget.shown;
}

/// Opaque while its side is shown, fading only once that side is leaving.
/// Goes by the status, not by in/out curves: a side that leaves before its own
/// entrance ended would keep the "in" curve and vanish without a fade.
class _OutgoingFade extends Animation<double>
    with AnimationWithParentMixin<double> {
  _OutgoingFade(this.parent);

  @override
  final Animation<double> parent;

  @override
  double get value => switch (parent.status) {
    AnimationStatus.forward || AnimationStatus.completed => 1,
    AnimationStatus.reverse => AppMotion.skeletonFade.transform(parent.value),
    AnimationStatus.dismissed => 0,
  };
}
