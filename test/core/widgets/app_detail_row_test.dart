import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _rowWidth = 600.0;

Future<void> _pump(
  WidgetTester tester, {
  required String label,
  required String value,
  double textScale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppLightTheme.theme,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: _rowWidth,
            child: AppDetailRow(label: label, value: value),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a value wider than 40 % stays on one line beside a short '
      'label', (tester) async {
    const value = 'Thu, 10 Dec · 8:30 PM';
    await _pump(tester, label: 'Pickup', value: 'PM');
    final oneLine = tester.getSize(find.text('PM')).height;

    await _pump(tester, label: 'Pickup', value: value);
    final size = tester.getSize(find.text(value));
    expect(size.width, greaterThan(_rowWidth * 0.4));
    expect(size.height, oneLine);
    expect(tester.getSize(find.text('Pickup')).height, lessThan(oneLine * 2));
  });

  testWidgets('a long label and value both wrap without overflowing', (
    tester,
  ) async {
    final label = 'Long label ' * 12;
    final value = 'Long value ' * 12;
    await _pump(tester, label: label, value: value, textScale: 1.5);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.text(value)).width,
      lessThanOrEqualTo(_rowWidth * AppSizes.detailRowValueMinFraction),
    );
  });
}
