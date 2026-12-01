import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/screens/trip_history_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

void main() {
  testWidgets('TripHistoryWidgetKeys are wired', (tester) async {
    await tester.pumpWidget(authApp(const TripHistoryScreen()));
    expect(find.byKey(TripHistoryWidgetKeys.page), findsOneWidget);
  });
}
