import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/profile_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  testWidgets('ProfileWidgetKeys are wired', (tester) async {
    await tester.pumpWidget(authApp(const ProfileScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(ProfileWidgetKeys.page), findsOneWidget);
    expect(find.byKey(ProfileWidgetKeys.logoutButton), findsOneWidget);
  });
}
