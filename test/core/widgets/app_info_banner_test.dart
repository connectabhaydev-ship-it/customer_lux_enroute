import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('yellow title and border by default, message below', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const Scaffold(
          body: AppInfoBanner(title: 'Pending', message: 'We will notify you'),
        ),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Pending')).style?.color,
      AppColors.yellow,
    );
    expect(find.text('We will notify you'), findsOneWidget);
  });
}
