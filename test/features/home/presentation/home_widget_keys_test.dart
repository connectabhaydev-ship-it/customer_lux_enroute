import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/home/presentation/screens/home_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  testWidgets('HomeWidgetKeys are wired', (tester) async {
    await tester.pumpWidget(authApp(const HomeScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeWidgetKeys.page), findsOneWidget);
    expect(find.byKey(HomeWidgetKeys.logoutButton), findsOneWidget);
  });
}
