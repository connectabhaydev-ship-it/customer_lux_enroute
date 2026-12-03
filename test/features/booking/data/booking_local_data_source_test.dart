import 'package:customer_lux_enroute/core/constants/constants.dart';
import 'package:customer_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:customer_lux_enroute/core/services/maps_service/place_address.dart';
import 'package:customer_lux_enroute/core/services/storage_service/storage_service.dart';
import 'package:customer_lux_enroute/features/booking/data/data_sources/local/booking_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// Secure storage in memory; nothing else is used.
class _SecureStorage implements BaseStorageService {
  final Map<String, String> values = {};

  @override
  Future<String?> getSecureString(String key) async => values[key];

  @override
  Future<void> setSecureString(String key, String value) async =>
      values[key] = value;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  PlaceAddress place(String id) => PlaceAddress(
    placeId: id,
    name: id,
    address: 'Queens',
    point: const GeoPoint(40.64, -73.77),
  );

  test('newest first, no duplicates, capped', () async {
    final source = BookingLocalDataSourceImpl(_SecureStorage());
    expect(await source.readRecentDropOffs(), isEmpty);
    for (var i = 0; i <= AppConstants.recentDropOffsLimit; i++) {
      await source.saveRecentDropOff(place('p$i'));
    }
    await source.saveRecentDropOff(place('p2'));
    final recent = await source.readRecentDropOffs();
    expect(recent.length, AppConstants.recentDropOffsLimit);
    expect(recent.first, place('p2'));
    expect(recent.where((p) => p.placeId == 'p2').length, 1);
    expect(recent.any((p) => p.placeId == 'p0'), isFalse);
  });

  test('remove forgets only that place', () async {
    final source = BookingLocalDataSourceImpl(_SecureStorage());
    await source.saveRecentDropOff(place('a'));
    await source.saveRecentDropOff(place('b'));
    await source.removeRecentDropOff(place('a'));
    expect(await source.readRecentDropOffs(), [place('b')]);
  });

  test('unreadable data reads as empty', () async {
    final storage = _SecureStorage()
      ..values[KeyConstants.recentDropOffs] = 'not json';
    expect(
      await BookingLocalDataSourceImpl(storage).readRecentDropOffs(),
      isEmpty,
    );
  });
}
