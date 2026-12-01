import 'package:meta/meta.dart';

import '../../domain/entities/session_entity.dart';
import 'user_model.dart';

/// Session as returned by login / verify-email and as stored securely.
/// Accepts `{data: {...}}` or a flat body (placeholder API).
@immutable
class SessionModel extends SessionEntity {
  const SessionModel({
    required super.accessToken,
    required super.refreshToken,
    required super.user,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final body = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    return SessionModel(
      accessToken: body['accessToken'] as String? ?? '',
      refreshToken: body['refreshToken'] as String? ?? '',
      user: UserModel.fromJson(
        body['user'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  factory SessionModel.fromEntity(SessionEntity e) => SessionModel(
    accessToken: e.accessToken,
    refreshToken: e.refreshToken,
    user: e.user,
  );

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'user': UserModel.fromEntity(user).toJson(),
  };
}
