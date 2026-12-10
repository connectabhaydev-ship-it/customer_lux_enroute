import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Forces every typed or pasted letter to upper case (terminal, flight
/// number). Pair it with `TextCapitalization.characters` for the keyboard.
@immutable
class UpperCaseFormatter extends TextInputFormatter {
  const UpperCaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
