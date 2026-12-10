import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_entity.dart';
import 'package:customer_lux_enroute/features/profile/data/data_sources/remote/profile_remote_data_source.dart';
import 'package:customer_lux_enroute/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/update_profile_param.dart';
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

  ProfileRepositoryImpl repository(
    FakeHttpAdapter adapter, {
    BaseFileUploadService upload = const _FakeUpload(),
  }) => ProfileRepositoryImpl(
    remote: ProfileRemoteDataSourceImpl(
      DioApiService(dio: Dio()..httpClientAdapter = adapter),
    ),
    authRepository: auth,
    fileUploadService: upload,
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

  group('updateProfile', () {
    setUp(
      () => auth.currentUser = const UserEntity(
        id: '64f',
        fullName: 'Old Name',
        email: 'rider@example.com',
        phone: '+15550000000',
        profilePic: 'https://x.co/old.jpg',
      ),
    );

    test('PUTs /api/users with firstName and profilePic', () async {
      final adapter = FakeHttpAdapter.fixed(200, {'message': 'Success'});

      await repository(adapter).updateProfile(
        const UpdateProfileParams(
          fullName: ' John ',
          profilePic: 'https://x.co/p.jpg',
        ),
      );

      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, ApiEndpoints.updateProfile);
      expect(request.data, {
        'firstName': 'John',
        'profilePic': 'https://x.co/p.jpg',
      });
    });

    test('sends only the changed contact fields', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'message': 'Success',
        'data': {'userId': '64f', 'firstName': 'Old Name', 'email': ''},
      });

      await repository(adapter).updateProfile(
        const UpdateProfileParams(mobile: '+15551112222', otpToken: '4321'),
      );
      await repository(adapter)
          .updateProfile(const UpdateProfileParams(email: ' new@example.com '));

      expect(adapter.requests.first.data, {
        'mobile': '+15551112222',
        'otpToken': 4321,
      });
      expect(adapter.requests.last.data, {'email': 'new@example.com'});
    });

    test('a response without a user is a failure; session unchanged', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'message': 'Success',
        'data': 'Success',
      });
      final before = auth.currentUser;

      final result = await repository(adapter)
          .updateProfile(const UpdateProfileParams(fullName: 'John'));

      expect(result.isLeft(), isTrue);
      expect(auth.currentUser, before);
    });

    test('a user in the response is merged and its message kept', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'message': 'Profile updated',
        'data': {'userId': '64f', 'firstName': 'Server Name', 'email': ''},
      });

      final result = await repository(adapter)
          .updateProfile(const UpdateProfileParams(fullName: 'John'));

      final saved = result.getOrElse(() => throw StateError('expected Right'));
      expect(saved.message, 'Profile updated');
      expect(auth.currentUser?.fullName, 'Server Name');
      expect(auth.currentUser?.phone, '+15550000000');
    });

    test('a server error is a Left and keeps the stored user', () async {
      final adapter = FakeHttpAdapter.fixed(400, {'message': 'bad'});

      final result = await repository(adapter)
          .updateProfile(const UpdateProfileParams(fullName: 'John'));

      expect(result.isLeft(), isTrue);
      expect(auth.currentUser?.fullName, 'Old Name');
    });
  });

  group('updateProfilePhoto', () {
    test('uploads the file, then PUTs only its URL', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'message': 'Success',
        'data': {'userId': '64f', 'profilePic': _FakeUpload.url},
      });

      final result = await repository(adapter).updateProfilePhoto('/tmp/a.jpg');

      expect(result.isRight(), isTrue);
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, ApiEndpoints.updateProfile);
      expect(request.data, {'profilePic': _FakeUpload.url});
      expect(auth.currentUser?.profilePic, _FakeUpload.url);
    });

    test('a failed upload is a Left and skips the PUT', () async {
      final adapter = FakeHttpAdapter.fixed(200, {'message': 'Success'});

      final result = await repository(
        adapter,
        upload: const _FakeUpload(fail: true),
      ).updateProfilePhoto('/tmp/a.jpg');

      expect(result.isLeft(), isTrue);
      expect(adapter.requests, isEmpty);
    });
  });
}

class _FakeUpload implements BaseFileUploadService {
  const _FakeUpload({this.fail = false});

  static const String url = 'https://x.co/new.jpg';

  final bool fail;

  @override
  Future<String> uploadImage(
    String filePath, {
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
    bool waitForStorage = false,
  }) async {
    if (fail) throw const DataFormatException('upload failed');
    return url;
  }
}
