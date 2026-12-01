import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

extension SkeletonizeX on Widget {
  /// Shows a skeleton of this widget while [loading].
  /// Pass an [effect] once the design system defines skeleton colours;
  /// otherwise skeletonizer's theme-aware default is used.
  Widget skeletonize({
    bool loading = true,
    bool ignorePointers = true,
    bool ignoreContainers = true,
    PaintingEffect? effect,
  }) => Skeletonizer(
    enabled: loading,
    ignorePointers: ignorePointers,
    ignoreContainers: ignoreContainers,
    enableSwitchAnimation: true,
    justifyMultiLineText: false,
    effect: effect,
    child: Skeleton.shade(shade: loading, child: this),
  );
}

extension PullToRefreshX on Widget {
  /// Wraps a scrollable in a [RefreshIndicator] (colours from the theme).
  Widget withPullToRefresh({required Future<void> Function() onRefresh}) =>
      RefreshIndicator(onRefresh: onRefresh, child: this);
}

extension PaddingX on Widget {
  Widget paddingAll(double value) =>
      Padding(padding: EdgeInsets.all(value), child: this);

  Widget paddingSymmetric({double horizontal = 0, double vertical = 0}) =>
      Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontal,
          vertical: vertical,
        ),
        child: this,
      );

  Widget paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) => Padding(
    padding: EdgeInsets.only(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
    ),
    child: this,
  );
}
