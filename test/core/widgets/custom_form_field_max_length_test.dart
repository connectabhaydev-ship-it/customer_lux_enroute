import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<TextField> pump(WidgetTester tester, CustomFormField f) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(body: f),
      ),
    );
    return tester.widget<TextField>(find.byType(TextField));
  }

  testWidgets('no maxLength applies the common limit without a counter', (
    tester,
  ) async {
    final field = await pump(tester, const CustomFormField());
    expect(field.maxLength, AppConstants.fieldMaxLength);
    expect(find.text('0/${AppConstants.fieldMaxLength}'), findsNothing);

    await tester.enterText(find.byType(TextField), 'a' * 250);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text.length,
      AppConstants.fieldMaxLength,
    );
  });

  testWidgets('an explicit maxLength keeps its counter', (tester) async {
    final field = await pump(tester, const CustomFormField(maxLength: 500));
    expect(field.maxLength, 500);
    expect(find.text('0/500'), findsOneWidget);
  });

  testWidgets('the counter ends 2 px from the field edge', (tester) async {
    await pump(tester, const CustomFormField(maxLength: 500));
    expect(
      tester.getRect(find.byType(TextField)).right -
          tester.getRect(find.text('0/500')).right,
      moreOrLessEquals(AppSpacing.xxs),
    );
  });

  testWidgets('showCounter: false keeps the limit, hides the counter', (
    tester,
  ) async {
    final field = await pump(
      tester,
      const CustomFormField(maxLength: 500, showCounter: false),
    );
    expect(field.maxLength, 500);
    expect(find.text('0/500'), findsNothing);
  });
}
