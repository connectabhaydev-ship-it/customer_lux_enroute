import 'dart:io';

import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/features/auth/data/data_sources/local/auth_local_data_source.dart';
import 'package:customer_lux_enroute/features/auth/data/data_sources/remote/auth_remote_data_source.dart';
import 'package:customer_lux_enroute/features/auth/data/models/session_model.dart';
import 'package:customer_lux_enroute/features/auth/data/models/user_model.dart';
import 'package:customer_lux_enroute/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:customer_lux_enroute/features/auth/data/services/auth_service.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/login_param.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';
import '../../../support/in_memory_hydrated_storage.dart';

const _session = SessionModel(
  accessToken: 'access-1',
  refreshToken: 'refresh-1',
  user: UserModel(id: '1', fullName: 'Alex', email: 'a@b.co'),
);

class _FakeRemote implements AuthRemoteDataSource {
  Exception? error;

  @override
  Future<SessionModel> login(LoginParams params) async {
    if (error != null) throw error!;
    return _session;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory dir;
  late BaseStorageService storage;
  late AuthLocalDataSource local;

  setUpAll(() {
    EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    );
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('auth_test');
    Hive.init(dir.path);
    FlutterSecureStorage.setMockInitialValues({});
    storage = await HiveStorageService(cacheStorage: InMemoryHydratedStorage())
        .init();
    local = AuthLocalDataSourceImpl(storage);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  AuthService service(FakeHttpAdapter adapter) => AuthService(
    local,
    storage,
    refreshDio: Dio()..httpClientAdapter = adapter,
  );

  test('session JSON round-trips', () {
    expect(SessionModel.fromJson(_session.toJson()), _session);
    expect(SessionModel.fromJson({'data': _session.toJson()}), _session);
  });

  test('startSession persists; a new service restores it on init', () async {
    final first = service(FakeHttpAdapter.fixed(200, {}));
    await first.startSession(_session);
    expect(first.authState.value, isTrue);

    final restarted = service(FakeHttpAdapter.fixed(200, {}));
    await restarted.init();
    expect(restarted.isAuthenticated, isTrue);
    expect(restarted.token, 'access-1');
  });

  test(
    'refreshToken updates tokens via the bare Dio; failure returns false',
    () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'accessToken': 'access-2',
        'refreshToken': 'refresh-2',
      });
      final auth = service(adapter);
      await auth.startSession(_session);
      expect(await auth.refreshToken(), isTrue);
      expect(auth.token, 'access-2');
      expect(adapter.requests.single.path, ApiEndpoints.refreshToken);

      final failing = service(
        FakeHttpAdapter.fixed(401, {'message': 'expired'}),
      );
      await failing.startSession(_session);
      expect(await failing.refreshToken(), isFalse);
    },
  );

  test('clearSession signs out and wipes the stored session', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    await auth.startSession(_session);
    await auth.clearSession();
    expect(auth.authState.value, isFalse);
    expect(await local.readSession(), isNull);
  });

  test('repository: login starts the session; errors become Left', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    final remote = _FakeRemote();
    final repo = AuthRepositoryImpl(remote: remote, authService: auth);
    const params = LoginParams(email: 'a@b.co', password: 'x');

    expect((await repo.login(params)).isRight(), isTrue);
    expect(auth.isAuthenticated, isTrue);

    remote.error = const BadRequestException('Wrong password');
    final result = await repo.login(params);
    expect(result.fold((e) => e.toString(), (_) => ''), 'Wrong password');
  });
}
