import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/localization/localization.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('MapFocusButton carries its key, tooltip and calls back', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: MapFocusButton(onTap: () => taps++)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.mapFocusButton), findsOneWidget);
    expect(_tooltip('My location'), findsOneWidget);
    await tester.tap(find.byKey(CommonWidgetKeys.mapFocusButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('MapFocusButton.recenter carries its key and tooltip', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(child: MapFocusButton.recenter(onTap: () => taps++)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(CommonWidgetKeys.mapRecenterButton), findsOneWidget);
    expect(_tooltip('Re-center map'), findsOneWidget);
    await tester.tap(find.byKey(CommonWidgetKeys.mapRecenterButton));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}

/// `find.byTooltip` only matches the framework's own `Tooltip`; the app's
/// tooltips come from `material_ui`.
Finder _tooltip(String message) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == message,
);
