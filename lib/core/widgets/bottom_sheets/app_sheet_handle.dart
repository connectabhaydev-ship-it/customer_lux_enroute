import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Drag handle at the top of a custom sheet (design: centred black pill).
/// Size and colour come from the bottom-sheet theme, so it matches the
/// handle of modal sheets (`showModalBottomSheet`).
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme.bottomSheetTheme;
    return Center(
      child: SizedBox.fromSize(
        size: theme.dragHandleSize,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.dragHandleColor,
            borderRadius: AppRadius.rFull,
          ),
        ),
      ),
    );
  }
}
