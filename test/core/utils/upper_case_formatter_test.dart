import 'package:customer_lux_enroute/core/utils/upper_case_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UpperCaseFormatter upper-cases typed and pasted text', () {
    const formatter = UpperCaseFormatter();
    final out = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: 'aa123b',
        selection: TextSelection.collapsed(offset: 6),
      ),
    );
    expect(out.text, 'AA123B');
    expect(out.selection.baseOffset, 6);
  });
}
