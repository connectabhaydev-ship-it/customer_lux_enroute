import 'dart:convert';

import '../../../../../core/constants/key_constants.dart';
import '../../../../../core/services/storage_service/storage_service.dart';
import '../../../domain/entities/session_entity.dart';
import '../../models/session_model.dart';

/// Session persistence in **secure** storage (tokens never go in Hive).
abstract class AuthLocalDataSource {
  Future<SessionEntity?> readSession();
  Future<void> saveSession(SessionEntity session);
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._storage);

  final BaseStorageService _storage;

  @override
  Future<SessionEntity?> readSession() async {
    final raw = await _storage.getSecureString(KeyConstants.authSession);
    if (raw == null || raw.isEmpty) return null;
    try {
      final session = SessionModel.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return session.accessToken.isEmpty ? null : session;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> saveSession(SessionEntity session) => _storage.setSecureString(
    KeyConstants.authSession,
    jsonEncode(SessionModel.fromEntity(session).toJson()),
  );
}
