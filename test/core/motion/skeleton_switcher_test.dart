import 'package:customer_lux_enroute/core/design_system/tokens/app_motion.dart';
import 'package:customer_lux_enroute/core/extensions/extensions.dart';
import 'package:customer_lux_enroute/core/motion/motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: child),
  ),
);

Widget _switcher({required bool loading}) => SkeletonSwitcher(
  loading: loading,
  skeleton: const Text('Skeleton'),
  child: const EntranceAnimation(child: Text('Content')),
);

/// Opacity of [text] on screen: every fade above it, multiplied.
double _opacity(WidgetTester tester, String text) => tester
    .widgetList<FadeTransition>(
      find.ancestor(
        of: find.text(text),
        matching: find.descendant(
          of: find.byType(SkeletonSwitcher),
          matching: find.byType(FadeTransition),
        ),
      ),
    )
    .fold(1, (value, fade) => value * fade.opacity.value);

void main() {
  testWidgets('content is opaque under the fading skeleton', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: true)));
    await tester.pumpWidget(_app(_switcher(loading: false)));
    await tester.pump(AppMotion.normal ~/ 2);

    expect(_opacity(tester, 'Content'), 1);
    expect(_opacity(tester, 'Skeleton'), inExclusiveRange(0, 1));
    final stack = tester.widget<Stack>(
      find.descendant(
        of: find.byType(SkeletonSwitcher),
        matching: find.byType(Stack),
      ),
    );
    expect(stack.children, hasLength(2));

    await tester.pumpAndSettle();
    expect(find.text('Skeleton'), findsNothing);
  });

  testWidgets('content without a skeleton keeps its entrance', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: false)));
    expect(_opacity(tester, 'Content'), 0);
    await tester.pumpAndSettle();
    expect(_opacity(tester, 'Content'), 1);
  });

  testWidgets('switches instantly with reduce motion', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: true), reduceMotion: true));
    await tester.pumpWidget(
      _app(_switcher(loading: false), reduceMotion: true),
    );
    await tester.pump();
    expect(find.text('Skeleton'), findsNothing);
  });

  testWidgets('skeletonize removes the shimmer once loaded', (tester) async {
    await tester.pumpWidget(_app(const Text('A').skeletonize()));
    expect(find.bySubtype<Skeletonizer>(), findsOneWidget);
    await tester.pumpWidget(_app(const Text('A').skeletonize(loading: false)));
    await tester.pumpAndSettle();
    expect(find.bySubtype<Skeletonizer>(), findsNothing);
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('a skeleton cut short fades out too', (tester) async {
    await tester.pumpWidget(_app(_switcher(loading: false)));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(_switcher(loading: true)));
    await tester.pump(AppMotion.normal ~/ 2);
    await tester.pumpWidget(_app(_switcher(loading: false)));
    await tester.pump(AppMotion.normal ~/ 10);
    expect(_opacity(tester, 'Skeleton'), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(find.text('Skeleton'), findsNothing);
  });
}
