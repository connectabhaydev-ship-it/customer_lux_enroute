import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:customer_lux_enroute/features/booking/presentation/screens/booking_request_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/auth_test_harness.dart';

/// A focused field keeps at least 50 px above the keyboard.
void main() {
  const screen = Size(390, 844);
  const keyboard = 336.0;
  const minGap = 50.0;

  void usePhone(WidgetTester tester) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = screen;
    addTearDown(tester.view.reset);
  }

  /// Focuses [field], opens the keyboard and checks the field is clear of it.
  Future<void> expectClear(WidgetTester tester, Finder field) async {
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.tap(field);
    for (final inset in [keyboard / 2, keyboard]) {
      tester.view.viewInsets = FakeViewPadding(bottom: inset);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    final rect = tester.getRect(field);
    expect(
      screen.height - keyboard - rect.bottom,
      greaterThanOrEqualTo(minGap),
    );
    expect(rect.top, greaterThanOrEqualTo(0));
  }

  Future<void> pumpLast(WidgetTester tester, Widget field, {Widget? action}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppScaffold(
            scrollable: true,
            bottomAction: action,
            body: Column(children: [const SizedBox(height: 900), field]),
          ),
        ),
      );

  testWidgets('last field of a form', (tester) async {
    usePhone(tester);
    await pumpLast(tester, const CustomFormField());
    await expectClear(tester, find.byType(CustomFormField));
  });

  testWidgets('multi-line field above a pinned button', (tester) async {
    usePhone(tester);
    await pumpLast(
      tester,
      const CustomFormField(maxLines: 5),
      action: AppButton.primary(label: 'Save', onPressed: () {}),
    );
    await expectClear(tester, find.byType(CustomFormField));
  });

  testWidgets('multi-line last field', (tester) async {
    usePhone(tester);
    await pumpLast(tester, const CustomFormField(maxLines: 5));
    await expectClear(tester, find.byType(CustomFormField));
  });

  testWidgets('OTP boxes', (tester) async {
    usePhone(tester);
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    await pumpLast(
      tester,
      OtpField(controller: controller, focusNode: focusNode, autofocus: false),
    );
    await expectClear(tester, find.byType(OtpField));
  });

  testWidgets('airport fields in the booking sheet', (tester) async {
    usePhone(tester);
    await setUpAuthScreens();
    await tester.pumpWidget(authApp(const BookingRequestScreen()));
    await tester.pumpAndSettle();
    final airport = find.byKey(BookingWidgetKeys.airportPickupCheckbox);
    await tester.ensureVisible(airport);
    await tester.tap(airport);
    await tester.pumpAndSettle();
    for (final key in [
      BookingWidgetKeys.airportTerminalField,
      BookingWidgetKeys.flightNumberField,
    ]) {
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await expectClear(tester, find.byKey(key));
      // Inside the sheet's visible part, not scrolled under its top edge.
      expect(
        tester.getRect(find.byKey(key)).top,
        greaterThanOrEqualTo(
          tester
              .getRect(
                find.descendant(
                  of: find.byKey(CommonWidgetKeys.draggableSheet),
                  matching: find.byType(CustomScrollView),
                ),
              )
              .top,
        ),
      );
    }
  });

  testWidgets('the form comes down evenly as the keyboard closes', (
    tester,
  ) async {
    usePhone(tester);
    const homeIndicator = 34.0;
    const step = 12.0;
    void keyboardAt(double height) {
      tester.view
        ..viewInsets = FakeViewPadding(bottom: height)
        ..viewPadding = const FakeViewPadding(bottom: homeIndicator)
        ..padding = FakeViewPadding(
          bottom: (homeIndicator - height).clamp(0, homeIndicator).toDouble(),
        );
    }

    keyboardAt(0);
    await pumpLast(tester, const CustomFormField());
    final field = find.byType(CustomFormField);
    await tester.ensureVisible(field);
    await tester.tap(field);
    keyboardAt(keyboard);
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();

    var top = tester.getRect(field).top;
    for (var height = keyboard - step; height >= 0; height -= step) {
      keyboardAt(height);
      await tester.pump();
      final next = tester.getRect(field).top;
      // No stall and no snap: close to the keyboard's own step every frame.
      expect(next - top, inInclusiveRange(step - 1, step * 1.25));
      top = next;
    }
    await tester.pumpAndSettle();
    expect(tester.getRect(field).top, moreOrLessEquals(top));
  });
}
