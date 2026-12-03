import 'dart:async';
import 'dart:convert';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/services/logger_service/logger_service.dart';
import '../../../../../core/services/maps_service/place_address.dart';
import '../../../../../core/services/storage_service/storage_service.dart';

/// Recent drop-offs of booked rides, newest first, for Choose Location's
/// and Home's suggestions. Kept in **secure** storage: a rider's places are private,
/// and secure storage is cleared on logout.
abstract class BookingLocalDataSource {
  Future<List<PlaceAddress>> readRecentDropOffs();

  /// Moves [place] to the front (no duplicates), keeping at most
  /// `AppConstants.recentDropOffsLimit`.
  Future<void> saveRecentDropOff(PlaceAddress place);

  /// Forgets [place] (the rider removed it from the suggestions).
  Future<void> removeRecentDropOff(PlaceAddress place);

  /// The new list after every save or remove (Home stays in step).
  Stream<List<PlaceAddress>> get recentDropOffChanges;

  Future<void> dispose();
}

class BookingLocalDataSourceImpl implements BookingLocalDataSource {
  BookingLocalDataSourceImpl(this._storage);

  final BaseStorageService _storage;
  final _changes = StreamController<List<PlaceAddress>>.broadcast();

  static const String _tag = 'BookingLocal';

  @override
  Future<List<PlaceAddress>> readRecentDropOffs() async {
    final raw = await _storage.getSecureString(KeyConstants.recentDropOffs);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => PlaceAddress.fromJson(e as Map<String, dynamic>))
          .toList();
    } on Object catch (e, s) {
      AppLogger.warning(
        'Recent drop-offs unreadable',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return const [];
    }
  }

  @override
  Future<void> saveRecentDropOff(PlaceAddress place) async {
    await _write(
      [place, ...await _without(place)].take(AppConstants.recentDropOffsLimit),
    );
  }

  @override
  Future<void> removeRecentDropOff(PlaceAddress place) async =>
      _write(await _without(place));

  Future<Iterable<PlaceAddress>> _without(PlaceAddress place) async =>
      (await readRecentDropOffs()).where((p) => !_same(p, place));

  @override
  Stream<List<PlaceAddress>> get recentDropOffChanges => _changes.stream;

  @override
  Future<void> dispose() => _changes.close();

  Future<void> _write(Iterable<PlaceAddress> places) async {
    final list = places.toList();
    await _storage.setSecureString(
      KeyConstants.recentDropOffs,
      jsonEncode(list.map((p) => p.toJson()).toList()),
    );
    if (!_changes.isClosed) _changes.add(list);
  }

  /// Same place: same provider id, else the same address and point.
  static bool _same(PlaceAddress a, PlaceAddress b) =>
      a.placeId != null && a.placeId == b.placeId ||
      a.label == b.label && a.point == b.point;
}
