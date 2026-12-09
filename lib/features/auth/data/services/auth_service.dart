import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../data_sources/local/auth_local_data_source.dart';

/// [BaseAuthService] for the app: holds the session in memory, persists it
/// in secure storage, exposes [authState] for the router, and refreshes the
/// access token with a **bare Dio** (never `ApiService` — rules → token refresh).
class AuthService implements BaseAuthService {
  AuthService(this._local, this._storage, this._badge, {Dio? refreshDio})
    : _refreshDio =
          refreshDio ??
          Dio(
            BaseOptions(
              baseUrl: EnvironmentConfig.instance.apiBaseUrl,
              connectTimeout: NetworkConstants.connectTimeout,
              receiveTimeout: NetworkConstants.receiveTimeout,
            ),
          );

  static const String _tag = 'Auth';

  final AuthLocalDataSource _local;
  final BaseStorageService _storage;
  final BaseAppBadgeService _badge;
  final Dio _refreshDio;
  final ValueNotifier<bool> _authState = ValueNotifier(false);
  SessionEntity? _session;

  SessionEntity? get session => _session;

  @override
  ValueListenable<bool> get authState => _authState;

  @override
  bool get isAuthenticated => _session != null;

  @override
  String? get token => _session?.accessToken;

  @override
  String? get userId => _session?.user.id;

  @override
  Future<void> init() async {
    _session = await _local.readSession();
    _authState.value = _session != null;
  }

  /// Called after login / email verification.
  Future<void> startSession(SessionEntity session) async {
    _session = session;
    await _local.saveSession(session);
    _authState.value = true;
  }

  /// Merges [user] (e.g. the profile response) into the session user and
  /// persists it, so the login and profile data stay one record. Returns the
  /// merged user, or null when signed out.
  Future<UserEntity?> updateUser(UserEntity user) async {
    final current = _session;
    if (current == null) return null;
    final updated = current.copyWith(user: current.user.mergedWith(user));
    _session = updated;
    await _local.saveSession(updated);
    return updated.user;
  }

  // TODO(auth): the backend has no refresh endpoint yet. Login stores an empty
  // refresh token, so this returns false and a 401 signs the user out.
  @override
  Future<bool> refreshToken() async {
    final current = _session;
    if (current == null || current.refreshToken.isEmpty) return false;
    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': current.refreshToken},
      );
      final json = response.data ?? const <String, dynamic>{};
      final body = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;
      final access = body['accessToken'] as String?;
      if (access == null || access.isEmpty) return false;
      final refreshed = current.copyWith(
        accessToken: access,
        refreshToken: body['refreshToken'] as String? ?? current.refreshToken,
      );
      _session = refreshed;
      await _local.saveSession(refreshed);
      return true;
    } on Object catch (e, s) {
      AppLogger.warning(
        'Token refresh request failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  /// Clears tokens + cached screen data; the router then shows Welcome.
  @override
  Future<void> clearSession() async {
    _session = null;
    await _storage.clearUserData();
    await _badge.clear(); // The unread count belonged to this user.
    _authState.value = false;
  }
}
