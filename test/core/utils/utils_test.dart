import 'dart:convert';

import 'package:customer_lux_enroute/core/extensions/string_extensions.dart';
import 'package:customer_lux_enroute/core/utils/date_time_utils.dart';
import 'package:customer_lux_enroute/core/utils/enum_utils.dart';
import 'package:customer_lux_enroute/core/utils/jwt_utils.dart';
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

  test('JwtUtils.claims reads the payload, null on bad tokens', () {
    String part(Map<String, dynamic> m) =>
        base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    final token =
        '${part({'alg': 'RS256'})}.${part({'sub': 'apple-1', 'email': 'a@b.c'})}.sig';
    expect(JwtUtils.claims(token), {'sub': 'apple-1', 'email': 'a@b.c'});
    expect(JwtUtils.claims(null), isNull);
    expect(JwtUtils.claims('a.b'), isNull);
    expect(JwtUtils.claims('a.%%%.c'), isNull);
  });

  test('isAppleRelayEmail spots Hide My Email addresses', () {
    expect('abc@privaterelay.appleid.com'.isAppleRelayEmail, isTrue);
    expect(' ABC@PrivateRelay.AppleId.com '.isAppleRelayEmail, isTrue);
    expect('rider@gmail.com'.isAppleRelayEmail, isFalse);
  });
}
