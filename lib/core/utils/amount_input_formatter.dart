import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Allows a money amount only: digits with at most one `.` and two
/// decimals (`12`, `12.5`, `12.50`). Any other edit is ignored.
@immutable
class AmountInputFormatter extends TextInputFormatter {
  const AmountInputFormatter();

  static final _amount = RegExp(r'^\d*\.?\d{0,2}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => _amount.hasMatch(newValue.text) ? newValue : oldValue;
}
