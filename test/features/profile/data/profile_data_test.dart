import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_entity.dart';
import 'package:customer_lux_enroute/features/profile/data/data_sources/remote/profile_remote_data_source.dart';
import 'package:customer_lux_enroute/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';

void main() {
  setUpAll(
    () => EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    ),
  );

  late RecordingAuthRepository auth;
  setUp(() => auth = RecordingAuthRepository());

  ProfileRepositoryImpl repository(FakeHttpAdapter adapter) =>
      ProfileRepositoryImpl(
        remote: ProfileRemoteDataSourceImpl(
          DioApiService(dio: Dio()..httpClientAdapter = adapter),
        ),
        authRepository: auth,
      );

  test('getProfile merges the response into the session user', () async {
    auth.currentUser = const UserEntity(
      id: '64f',
      fullName: 'Old Name',
      email: 'rider@example.com',
      phone: '+15550000000',
    );
    final adapter = FakeHttpAdapter.fixed(200, {
      'data': {
        'userId': '64f',
        'firstName': 'John',
        'email': '',
        'profilePic': 'https://x.co/p.jpg',
      },
    });

    await repository(adapter).getProfile();

    expect(auth.calls, contains('updateCurrentUser'));
    expect(auth.currentUser?.fullName, 'John');
    // Empty or missing values keep the stored (login) data.
    expect(auth.currentUser?.email, 'rider@example.com');
    expect(auth.currentUser?.phone, '+15550000000');
    expect(auth.currentUser?.profilePic, 'https://x.co/p.jpg');
  });

  test('getProfile GETs /api/users/profile and maps the user', () async {
    final adapter = FakeHttpAdapter.fixed(200, {
      'statusCode': 200,
      'message': 'Success',
      'data': {
        'userId': '64f',
        'firstName': 'John',
        'mobile': '+15551234567',
        'email': 'rider@example.com',
        'profilePic': 'https://x.co/p.jpg',
      },
    });

    final user = (await repository(
      adapter,
    ).getProfile()).getOrElse(() => throw StateError('expected a user'));

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, ApiEndpoints.userProfile);
    expect(user.id, '64f');
    expect(user.fullName, 'John');
    expect(user.phone, '+15551234567');
    expect(user.profilePic, 'https://x.co/p.jpg');
  });

  test('an empty profilePic maps to null', () async {
    final adapter = FakeHttpAdapter.fixed(200, {
      'data': {
        'userId': '1',
        'firstName': 'A',
        'email': 'a@b.co',
        'profilePic': '',
      },
    });

    final result = await repository(adapter).getProfile();

    expect(result.isRight(), isTrue);
    result.fold((_) {}, (user) => expect(user.profilePic, isNull));
  });

  test('a server error is a Left', () async {
    final adapter = FakeHttpAdapter.fixed(500, {'message': 'boom'});

    final result = await repository(adapter).getProfile();

    expect(result.isLeft(), isTrue);
  });
}
