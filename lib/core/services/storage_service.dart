import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key-value storage.
/// - **local** (`SharedPreferences`): non-sensitive flags and preferences.
/// - **secure** (`FlutterSecureStorage`): tokens and anything sensitive.
///
/// Keys live in `KeyConstants`. Call [init] before use (done in DI).
class StorageService {
  StorageService({FlutterSecureStorage? secureStorage})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;
  late final SharedPreferences _localStorage;

  Future<StorageService> init() async {
    _localStorage = await SharedPreferences.getInstance();
    return this;
  }

  // ── Local ──

  Future<void> setString(String key, String value) =>
      _localStorage.setString(key, value);
  String? getString(String key) => _localStorage.getString(key);

  Future<void> setStringList(String key, List<String> value) =>
      _localStorage.setStringList(key, value);
  List<String>? getStringList(String key) => _localStorage.getStringList(key);

  Future<void> setBool(String key, {required bool value}) =>
      _localStorage.setBool(key, value);
  bool? getBool(String key) => _localStorage.getBool(key);

  Future<void> setInt(String key, int value) =>
      _localStorage.setInt(key, value);
  int? getInt(String key) => _localStorage.getInt(key);

  Future<void> setDouble(String key, double value) =>
      _localStorage.setDouble(key, value);
  double? getDouble(String key) => _localStorage.getDouble(key);

  Future<void> removeLocal(String key) => _localStorage.remove(key);
  Future<void> clearLocal() => _localStorage.clear();

  // ── Secure ──

  Future<void> setSecureString(String key, String value) =>
      _secureStorage.write(key: key, value: value);

  /// Returns null if the key is missing. If the keystore entry was invalidated
  /// (e.g. after a device restore) secure storage is wiped and null returned.
  Future<String?> getSecureString(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } on Exception {
      await clearSecure();
      return null;
    }
  }

  Future<void> removeSecure(String key) => _secureStorage.delete(key: key);
  Future<void> clearSecure() => _secureStorage.deleteAll();

  /// Clears local and secure storage (logout).
  Future<void> clearAll() => Future.wait([clearLocal(), clearSecure()]);
}
