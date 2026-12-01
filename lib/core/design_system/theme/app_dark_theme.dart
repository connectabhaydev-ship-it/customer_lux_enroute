import 'package:flutter/material.dart';

// Build the dark theme from the tokens and component themes.
abstract final class AppDarkTheme {
  static ThemeData get theme => ThemeData(brightness: Brightness.dark);
}
