import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/localization/localization.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TextEditingController controller;
  late FocusNode focusNode;

  setUp(() {
    controller = TextEditingController();
    focusNode = FocusNode();
  });

  tearDown(() {
    controller.dispose();
    focusNode.dispose();
  });

  Future<void> pump(WidgetTester tester, {ValueChanged<String>? onCompleted}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Form(
              child: OtpField(
                controller: controller,
                focusNode: focusNode,
                onCompleted: onCompleted,
              ),
            ),
          ),
        ),
      );

  testWidgets('shows 6 dash boxes, fills digits and completes', (tester) async {
    String? completed;
    await pump(tester, onCompleted: (code) => completed = code);
    await tester.pump(); // autofocus applies after the first frame
    expect(
      find.text('—'),
      findsNWidgets(5),
    ); // active box shows the cursor instead

    await tester.enterText(find.byKey(CommonWidgetKeys.otpInput), '12a34');
    await tester.pump();
    expect(controller.text, '1234'); // digits only
    for (final d in ['1', '2', '3', '4']) {
      expect(find.text(d), findsOneWidget);
    }
    expect(completed, isNull);

    await tester.enterText(find.byKey(CommonWidgetKeys.otpInput), '1234567');
    await tester.pump();
    expect(controller.text, '123456'); // capped at 6
    expect(completed, '123456');
  });

  testWidgets('validates against the controller text', (tester) async {
    await pump(tester);
    final form = tester.state<FormState>(find.byType(Form));
    controller.text = '12';
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('OTP must be 6 digits long'), findsOneWidget);

    controller.text = '123456';
    expect(form.validate(), isTrue);
  });
}
