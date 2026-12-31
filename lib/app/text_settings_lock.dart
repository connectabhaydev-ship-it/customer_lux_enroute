import 'package:flutter/widgets.dart';

import '../core/design_system/design_system.dart';

/// Limits how far the phone's text settings can change the app's text:
/// - font size: between [AppFonts.minTextScale] and [AppFonts.maxTextScale]
///   (never below the design size, slightly larger at most);
/// - bold text: ignored, so every text keeps its own weight.
///
/// Sits above the toast overlay and `MaterialApp`, so screens, dialogs, sheets
/// and toasts all follow.
class TextSettingsLock extends StatelessWidget {
  const TextSettingsLock({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    return MediaQuery(
      data: data.copyWith(
        textScaler: data.textScaler.clamp(
          minScaleFactor: AppFonts.minTextScale,
          maxScaleFactor: AppFonts.maxTextScale,
        ),
        boldText: false,
      ),
      child: child,
    );
  }
}
