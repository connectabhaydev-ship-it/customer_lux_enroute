import 'package:flutter/material.dart';

// Build the light theme from the tokens and component themes.
abstract final class AppLightTheme {
  static ThemeData get theme => ThemeData(brightness: Brightness.light);
}
