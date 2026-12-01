import 'package:flutter/material.dart';

import '../../tokens/app_radius.dart';
import '../../tokens/app_sizes.dart';

abstract final class CustomBottomSheetTheme {
  static BottomSheetThemeData light(ColorScheme colors) => BottomSheetThemeData(
    backgroundColor: colors.surface,
    modalBackgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    showDragHandle: true,
    dragHandleColor: colors.outlineVariant,
    dragHandleSize: const Size(
      AppSizes.bottomSheetDragHandleWidth,
      AppSizes.bottomSheetDragHandleHeight,
    ),
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.bottomSheet),
  );
}
