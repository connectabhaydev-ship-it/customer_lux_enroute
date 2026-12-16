import 'package:customer_lux_enroute/core/utils/date_time_utils.dart';
import 'package:customer_lux_enroute/core/utils/enum_utils.dart';
import 'package:flutter_test/flutter_test.dart';

enum _Status { pending, confirmed }

void main() {
  group('EnumUtils.fromBackendKey', () {
    test('matches case-insensitively', () {
      expect(
        EnumUtils.fromBackendKey(_Status.values, 'CONFIRMED', (e) => e.name),
        _Status.confirmed,
      );
    });
    test('returns null for unknown or null', () {
      expect(
        EnumUtils.fromBackendKey(_Status.values, 'x', (e) => e.name),
        isNull,
      );
      expect(
        EnumUtils.fromBackendKey(_Status.values, null, (e) => e.name),
        isNull,
      );
    });
  });

  group('DateTimeUtils', () {
    test('formatSeconds', () {
      expect(DateTimeUtils.formatSeconds(65), '01:05');
    });
  });
}
