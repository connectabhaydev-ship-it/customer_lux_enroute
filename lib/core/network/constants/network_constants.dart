import 'package:dio/dio.dart';
import 'package:meta/meta.dart';

@immutable
abstract final class NetworkConstants {
  const NetworkConstants._();

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const String contentTypeJson = 'application/json';
  static const String acceptJson = 'application/json';
  static const ResponseType responseTypeJson = ResponseType.json;

  /// The backend sends and expects the raw JWT here (no `Bearer` prefix).
  static const String authorizationHeader = 'Authorization';

  /// The generic `message` the backend sends when it has nothing readable.
  static const String genericSuccessMessage = 'Success';
}
