import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<BorderRadius> radiusOf(WidgetTester tester, CustomFormField f) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: Scaffold(body: f),
      ),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    return (field.decoration!.enabledBorder! as OutlineInputBorder)
        .borderRadius;
  }

  testWidgets('borderRadius replaces the pill; none keeps it', (tester) async {
    expect(
      await radiusOf(
        tester,
        const CustomFormField(
          maxLines: 4,
          borderRadius: AppRadius.inputMultiline,
        ),
      ),
      AppRadius.inputMultiline,
    );
    expect(
      await radiusOf(tester, const CustomFormField(maxLines: 4)),
      AppRadius.input,
    );
  });
}
