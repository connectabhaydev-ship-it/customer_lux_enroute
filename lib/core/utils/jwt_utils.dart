import 'dart:convert';

import 'package:meta/meta.dart';

/// Reads a JWT's claims **without verifying it**. Only for values the server
/// verifies again (e.g. the Apple identity token's `sub` on Android).
@immutable
abstract final class JwtUtils {
  const JwtUtils._();

  /// The payload claims, or null when [token] isn't a readable JWT.
  static Map<String, dynamic>? claims(String? token) {
    final parts = token?.split('.');
    if (parts == null || parts.length != 3) return null;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final map = jsonDecode(payload);
      return map is Map<String, dynamic> ? map : null;
    } on FormatException {
      return null;
    }
  }
}
