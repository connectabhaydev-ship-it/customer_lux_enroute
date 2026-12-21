import 'package:customer_lux_enroute/features/booking/data/models/hourly_settings_model.dart';
import 'package:customer_lux_enroute/features/booking/domain/entities/hourly_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  HourlySettings settings(num min, num max, num gap) => HourlySettings(
    minBookingHours: min,
    maxBookingHours: max,
    hourGap: gap,
    includedMilesPerHour: 20,
  );

  group('HourlySettings.hourOptions', () {
    test('min → max by a whole gap', () {
      expect(settings(2, 12, 1).hourOptions, [
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        12,
      ]);
    });

    test('half-hour gap keeps whole values as int', () {
      final options = settings(2, 4, 0.5).hourOptions;
      expect(options, [2, 2.5, 3, 3.5, 4]);
      expect(options.first, isA<int>());
    });

    test('stops at or below max', () {
      expect(settings(2, 6, 3).hourOptions, [2, 5]);
    });

    test('a zero gap offers only the minimum', () {
      expect(settings(2, 12, 0).hourOptions, [2]);
    });

    test('max below min offers nothing', () {
      expect(settings(5, 3, 1).hourOptions, isEmpty);
    });
  });

  test('includedMilesFor multiplies by the miles per hour', () {
    expect(settings(2, 12, 1).includedMilesFor(3), 60);
    expect(settings(2, 12, 0.5).includedMilesFor(2.5), 50);
  });

  group('HourlySettingsModel', () {
    test('reads the API data and round-trips through toJson', () {
      final model = HourlySettingsModel.fromJson(const {
        'minBookingHours': 2,
        'maxBookingHours': 12,
        'hourGap': 1,
        'includedMilesPerHour': 20,
      });
      expect(model.props, settings(2, 12, 1).props);
      expect(HourlySettingsModel.fromJson(model.toJson()), model);
    });

    test('missing miles per hour reads as 0', () {
      final model = HourlySettingsModel.fromJson(const {
        'minBookingHours': 2,
        'maxBookingHours': 12,
        'hourGap': 1,
      });
      expect(model.includedMilesPerHour, 0);
    });

    test('a missing hour range throws', () {
      expect(
        () => HourlySettingsModel.fromJson(const {'minBookingHours': 2}),
        throwsA(anything),
      );
    });
  });
}
