import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

/// Loader size, from [AppSizes] progress-indicator tokens.
enum AppLoadingSize {
  /// 16 dp: inline next to text.
  small(AppSizes.progressIndicatorSm),

  /// 24 dp: inside buttons and list rows.
  medium(AppSizes.progressIndicatorMd),

  /// 48 dp: a whole screen or section loading.
  large(AppSizes.progressIndicatorLg);

  const AppLoadingSize(this.dimension);

  final double dimension;
}

/// The app's only loading indicator. Never use `CircularProgressIndicator`,
/// `LinearProgressIndicator` or `CupertinoActivityIndicator` directly
/// (enforced by `test/architecture/single_loader_test.dart`).
///
/// ```dart
/// const AppLoadingIndicator()                          // medium, primary colour
/// AppLoadingIndicator(color: colors.onPrimary)        // on a dark button
/// const AppLoadingIndicator.page()                     // centred, large: full screen / section
/// ```
/// For content placeholders use `skeletonize()` instead of a spinner.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    this.size = AppLoadingSize.medium,
    this.color,
    super.key,
  }) : _centered = false;

  /// Large and centred in the available space.
  const AppLoadingIndicator.page({this.color, super.key})
    : size = AppLoadingSize.large,
      _centered = true;

  final AppLoadingSize size;

  /// Defaults to the theme's primary colour.
  final Color? color;
  final bool _centered;

  @override
  Widget build(BuildContext context) {
    final indicator = SizedBox.square(
      dimension: size.dimension,
      child: CircularProgressIndicator(
        strokeWidth: AppSizes.borderThick,
        color: color ?? Theme.of(context).colorScheme.primary,
      ),
    );
    return _centered ? Center(child: indicator) : indicator;
  }
}
