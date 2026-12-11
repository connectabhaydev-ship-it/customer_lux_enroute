import 'dart:async';

import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Sheet handles stay in place while the content scrolls.
void main() {
  Widget app(Widget home) => MaterialApp(
    theme: AppLightTheme.theme,
    home: Scaffold(body: home),
  );

  testWidgets('draggable sheet: handle is pinned and drags the sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Stack(
          children: [
            AppDraggableSheet(
              child: Column(
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 50, child: Text('row $i')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final handle = find.byType(AppSheetHandle);
    final resting = tester.getTopLeft(handle).dy;

    // Drag the handle itself: the sheet opens fully.
    await tester.drag(handle, const Offset(0, -400));
    await tester.pumpAndSettle();
    final open = tester.getTopLeft(handle).dy;
    expect(open, lessThan(resting));

    // Scroll the content: the handle stays, the first row goes under it.
    await tester.drag(find.text('row 5'), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(handle).dy, open);
    expect(tester.getTopLeft(find.text('row 0')).dy, lessThan(open));
  });

  testWidgets('option sheet: title stays while a long list scrolls', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => unawaited(
              AppOptionSheet.show<int>(
                context,
                title: 'title',
                options: [
                  for (var i = 0; i < 30; i++)
                    AppOption(value: i, label: 'option $i'),
                ],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final title = tester.getTopLeft(find.text('title')).dy;
    final first = tester.getTopLeft(find.text('option 0')).dy;

    await tester.drag(find.text('option 1'), const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('title')).dy, title);
    expect(tester.getTopLeft(find.text('option 0')).dy, lessThan(first));
  });
}
