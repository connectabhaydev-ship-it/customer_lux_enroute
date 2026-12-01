import 'package:flutter/material.dart';

import '../../tokens/app_elevation.dart';
import '../../tokens/app_radius.dart';

abstract final class CustomCardTheme {
  static CardThemeData light(ColorScheme colors) => CardThemeData(
    color: colors.surface,
    surfaceTintColor: Colors.transparent,
    shadowColor: colors.shadow,
    elevation: AppElevation.card,
    margin: EdgeInsets.zero,
    shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
  );
}
