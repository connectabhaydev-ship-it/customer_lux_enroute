import 'package:customer_lux_enroute/core/services/storage_service/storage_service.dart';

/// Secure storage in memory; nothing else is used.
class FakeSecureStorage implements BaseStorageService {
  final Map<String, String> values = {};

  @override
  Future<String?> getSecureString(String key) async => values[key];

  @override
  Future<void> setSecureString(String key, String value) async =>
      values[key] = value;

  @override
  Future<void> removeSecure(String key) async => values.remove(key);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
