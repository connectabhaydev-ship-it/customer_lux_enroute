import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/trip_history/domain/entities/trip_entity.dart';
import 'package:customer_lux_enroute/features/trip_history/presentation/widgets/trip_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/auth_test_harness.dart';

/// Long values seen in the booking list API.
final _trip = TripEntity(
  id: 't1',
  vehicleType: 'Business SUV with a very long vehicle class name',
  durationMinutes: 1301,
  distanceMiles: 1357.06,
  fare: 8482.4,
  currencyCode: 'USD',
  pickupAddress:
      'Sixth Floor, Atrium, C-204, Phase 8B, Industrial Area, Sector 74, '
      'Sahibzada Ajit Singh Nagar, Punjab 140307, India',
  dropOffAddress:
      'Gurudwara Singh Sabha, 8, Sector 71, Sahibzada Ajit Singh Nagar, '
      'Punjab 160071, India',
  scheduledAt: DateTime(2026, 12, 3, 23, 30),
  status: TripStatus.driverAssigned,
  amountPaid: 8482.4,
);

void main() {
  for (final width in [320.0, 360.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('TripCard fits at $width dp, text x$scale', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          authApp(
            MediaQuery(
              data: MediaQueryData(
                size: Size(width, 900),
                textScaler: TextScaler.linear(scale),
              ),
              child: Scaffold(
                body: SingleChildScrollView(child: TripCard(trip: _trip)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('card and link each open the trip once', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      authApp(
        Scaffold(
          body: SingleChildScrollView(
            child: TripCard(trip: _trip, onViewDetails: () => opened++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(_trip.vehicleType));
    await tester.pumpAndSettle();
    expect(opened, 1);
    await tester.tap(find.byKey(TripHistoryWidgetKeys.viewDetailsLink('t1')));
    await tester.pumpAndSettle();
    expect(opened, 2);
  });
}
