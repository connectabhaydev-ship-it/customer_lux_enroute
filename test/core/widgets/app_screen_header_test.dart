import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('title uses Heading 2, subtitle is gray', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        home: const Scaffold(
          body: AppScreenHeader(title: 'Welcome back', subtitle: 'Sign in'),
        ),
      ),
    );
    final title = tester.widget<Text>(find.text('Welcome back')).style;
    expect(title?.fontSize, 24);
    expect(title?.fontWeight, FontWeight.w600);
    expect(
      tester.widget<Text>(find.text('Sign in')).style?.color,
      AppLightTheme.colorScheme.onSurfaceVariant,
    );
  });
}
