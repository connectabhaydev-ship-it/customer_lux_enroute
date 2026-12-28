import 'dart:io';

import 'package:customer_lux_enroute/config/env/env.dart';
import 'package:customer_lux_enroute/core/constants/app_constants.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/features/auth/data/data_sources/local/auth_local_data_source.dart';
import 'package:customer_lux_enroute/features/auth/data/data_sources/remote/auth_remote_data_source.dart';
import 'package:customer_lux_enroute/features/auth/data/models/request/social_login_request_model.dart';
import 'package:customer_lux_enroute/features/auth/data/models/session_model.dart';
import 'package:customer_lux_enroute/features/auth/data/models/user_model.dart';
import 'package:customer_lux_enroute/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:customer_lux_enroute/features/auth/data/services/auth_service.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/change_password_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/login_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/resend_otp_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/reset_password_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/sign_up_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/social_login_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_availability_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/verify_otp_param.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../../support/fake_app_badge_service.dart';
import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';
import '../../../support/fake_notification_service.dart';
import '../../../support/in_memory_hydrated_storage.dart';

const _session = SessionModel(
  accessToken: 'access-1',
  refreshToken: 'refresh-1',
  user: UserModel(id: '1', fullName: 'Alex', email: 'a@b.co'),
);

const _signUp = SignUpParams(
  fullName: ' Dev Team ',
  email: ' dev@x.co ',
  phone: '15551234567',
  password: 'Secret#1',
);

class _FakeAppInfo implements BaseAppInfoService {
  const _FakeAppInfo();

  @override
  String get version => '1.2.3';

  @override
  String get packageName => 'com.example.app';

  @override
  String? get androidCertSha1 => null;
}

class _FakeSocialAuth implements BaseSocialAuthService {
  @override
  bool isConfigured(SocialProvider provider) => true;

  @override
  Future<SocialAccount?> signIn(SocialProvider provider) async => null;

  @override
  Future<void> signOut() async {}
}

class _FakeRemote implements AuthRemoteDataSource {
  Exception? error;

  @override
  Future<void> logout() async {
    if (error != null) throw error!;
  }

  @override
  Future<SessionModel> login(LoginParams params) async {
    if (error != null) throw error!;
    return _session;
  }

  @override
  Future<SessionModel?> socialLogin(SocialLoginParams params) async => _session;

  @override
  Future<String> deleteAccount() async {
    if (error != null) throw error!;
    return 'Account deleted';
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
    FakeAppBadgeService(),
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
      // expect(adapter.requests.single.path, ApiEndpoints.refreshToken);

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
    final repo = AuthRepositoryImpl(
      remote: remote,
      authService: auth,
      socialAuth: _FakeSocialAuth(),
    );
    const params = LoginParams(email: 'a@b.co', password: 'x');

    expect((await repo.login(params)).isRight(), isTrue);
    expect(auth.isAuthenticated, isTrue);

    remote.error = const BadRequestException('Wrong password');
    final result = await repo.login(params);
    expect(result.fold((e) => e.toString(), (_) => ''), 'Wrong password');
  });

  test('social sign-in is remembered until an email sign-in', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    final repo = AuthRepositoryImpl(
      remote: _FakeRemote(),
      authService: auth,
      socialAuth: _FakeSocialAuth(),
    );
    await repo.socialLogin(
      const SocialLoginParams(provider: SocialProvider.google, providerId: 'g'),
    );
    // A profile response doesn't carry the provider; the merge keeps it.
    final merged = await repo.updateCurrentUser(
      const UserModel(id: '1', fullName: 'New Name', email: 'a@b.co'),
    );
    expect(merged?.fullName, 'New Name');
    expect(merged?.canChangePassword, isFalse);
    final stored = await local.readSession();
    expect(stored?.user.socialProvider, SocialProvider.google);

    await repo.login(const LoginParams(email: 'a@b.co', password: 'x'));
    expect(repo.currentUser?.canChangePassword, isTrue);
  });

  group('login API', () {
    AuthRemoteDataSourceImpl remote(FakeHttpAdapter adapter) =>
        AuthRemoteDataSourceImpl(
          DioApiService(dio: Dio()..httpClientAdapter = adapter),
          const _FakeAppInfo(),
          FakeNotificationService(),
        );
    const params = LoginParams(email: ' dev@x.co ', password: 'Secret#1');
    const body = {
      'statusCode': 200,
      'message': 'Success',
      'data': {
        'userId': 'u-1',
        'firstName': 'Dev Team',
        'mobile': '+18091771052',
        'email': 'dev@x.co',
      },
    };

    test(
      'reads the token from the Authorization header and maps the user',
      () async {
        final adapter = FakeHttpAdapter.fixed(
          200,
          body,
          responseHeaders: {
            'authorization': ['jwt-1'],
          },
        );
        final session = await remote(adapter).login(params);

        expect(adapter.requests.single.path, ApiEndpoints.login);
        expect(adapter.requests.single.data, {
          'email': 'dev@x.co',
          'password': 'Secret#1',
          'deviceToken': 'fcm-token',
          'version': '1.2.3',
        });
        expect(session.accessToken, 'jwt-1');
        expect(session.refreshToken, isEmpty);
        expect(
          session.user,
          const UserModel(
            id: 'u-1',
            fullName: 'Dev Team',
            email: 'dev@x.co',
            phone: '+18091771052',
          ),
        );
      },
    );

    test('logout posts to the logout endpoint', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'status': 'Success',
        'data': {'apiId': 'api-1', 'data': 'Logged Out successfully'},
      });
      await remote(adapter).logout();
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, ApiEndpoints.logout);
    });

    test('forgot password sends an FP code to the mobile', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Verification code generated successfully',
      });
      final message = await remote(adapter).forgotPassword(' 15551234567 ');
      expect(message, 'Verification code generated successfully');
      expect(adapter.requests.single.path, ApiEndpoints.otpCreate);
      expect(adapter.requests.single.data, {
        'mobile': '+15551234567',
        'type': 'FP',
      });
    });

    test('check availability posts email + mobile', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Continue for OTP.',
      });
      final message = await remote(adapter).checkUserAvailability(
        UserAvailabilityParams(email: _signUp.email, mobile: _signUp.phone),
      );
      expect(message, 'Continue for OTP.');
      expect(adapter.requests.single.path, ApiEndpoints.checkUserAvailability);
      expect(adapter.requests.single.data, {
        'email': 'dev@x.co',
        'mobile': '+15551234567',
      });
    });

    test('check availability posts only the field being changed', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Continue for OTP.',
      });
      await remote(
        adapter,
      ).checkUserAvailability(const UserAvailabilityParams(email: ' a@x.co '));
      expect(adapter.requests.single.data, {'email': 'a@x.co'});
    });

    test('a taken mobile surfaces the server reason', () async {
      final adapter = FakeHttpAdapter.fixed(400, {
        'statusCode': 400,
        'message': 'Failure',
        'data': 'Mobile number already registered',
      });
      await expectLater(
        remote(adapter).checkUserAvailability(
          UserAvailabilityParams(email: _signUp.email, mobile: _signUp.phone),
        ),
        throwsA(predicate((e) => '$e' == 'Mobile number already registered')),
      );
    });

    test(
      'register posts the form + otpToken and reads the token header',
      () async {
        final adapter = FakeHttpAdapter.fixed(
          200,
          body,
          responseHeaders: {
            'authorization': ['jwt-2'],
          },
        );
        final session = await remote(adapter)
            .register(_signUp.withOtpToken('482913'));
        expect(session.accessToken, 'jwt-2');
        expect(session.user.id, 'u-1');
        expect(adapter.requests.single.path, ApiEndpoints.register);
        expect(adapter.requests.single.data, {
          'userType': 'app',
          'firstName': 'Dev Team',
          'email': 'dev@x.co',
          'mobile': '+15551234567',
          'password': 'Secret#1',
          'otpToken': 482913,
          'deviceToken': 'fcm-token',
          'version': '1.2.3',
        });
      },
    );

    test('OTP create / verify send email instead of mobile', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': {'token': 482913, 'type': 'UU'},
      });
      await remote(adapter).resendOtp(
        const ResendOtpParams(
          email: ' new@example.com ',
          purpose: OtpPurpose.updateUser,
        ),
      );
      await remote(adapter).verifyOtp(
        const VerifyOtpParams(
          email: 'new@example.com',
          otp: '1234',
          purpose: OtpPurpose.updateUser,
        ),
      );
      expect(adapter.requests.first.path, ApiEndpoints.otpCreate);
      expect(adapter.requests.first.data, {
        'email': 'new@example.com',
        'type': 'UU',
      });
      expect(adapter.requests.last.data, {
        'email': 'new@example.com',
        'otp': 1234,
        'type': 'UU',
      });
    });

    test('verify reset code returns data.token as the otpToken', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': {'token': 4866266, 'type': 'FP'},
      });
      final token = await remote(adapter).verifyOtp(
        const VerifyOtpParams(
          mobile: '15551234567',
          otp: '1234',
          purpose: OtpPurpose.resetPassword,
        ),
      );
      expect(token, '4866266');
      expect(adapter.requests.single.path, ApiEndpoints.otpVerify);
      expect(adapter.requests.single.data, {
        'mobile': '+15551234567',
        'otp': 1234,
        'type': 'FP',
      });
    });

    test(
      'reset password sends mobile, newPassword and a numeric otpToken',
      () async {
        final adapter = FakeHttpAdapter.fixed(200, {
          'statusCode': 200,
          'message': 'Success',
          'data': 'Password reset',
        });
        await remote(adapter).resetPassword(
          const ResetPasswordParams(
            mobile: '+15551234567',
            resetToken: '482913',
            password: 'Secret#1',
          ),
        );
        expect(adapter.requests.single.path, ApiEndpoints.resetPassword);
        expect(adapter.requests.single.data, {
          'mobile': '+15551234567',
          'newPassword': 'Secret#1',
          'otpToken': 482913,
        });
      },
    );

    test(
      'changePassword posts old/new password and returns the message',
      () async {
        final adapter = FakeHttpAdapter.fixed(200, {
          'statusCode': 200,
          'message': 'Success',
          'data': 'Password changed',
        });
        final message = await remote(adapter).changePassword(
          const ChangePasswordParams(
            oldPassword: 'Secret#1',
            newPassword: 'Secret#2',
          ),
        );
        expect(adapter.requests.single.method, 'POST');
        expect(adapter.requests.single.path, ApiEndpoints.changePassword);
        expect(adapter.requests.single.data, {
          'oldPassword': 'Secret#1',
          'newPassword': 'Secret#2',
        });
        expect(message, 'Password changed');
      },
    );

    test(
      'deleteAccount puts to the endpoint and returns the message',
      () async {
        final adapter = FakeHttpAdapter.fixed(200, {
          'statusCode': 200,
          'message': 'Success',
          'data': 'Account deleted',
        });
        final message = await remote(adapter).deleteAccount();
        expect(adapter.requests.single.method, 'PUT');
        expect(adapter.requests.single.path, ApiEndpoints.deleteMyAccount);
        expect(message, 'Account deleted');
      },
    );

    test('fails when the token header is missing', () {
      expect(
        remote(FakeHttpAdapter.fixed(200, body)).login(params),
        throwsA(isA<DataFormatException>()),
      );
    });
  });

  test(
    'repository: logout clears the session even when the API fails',
    () async {
      final auth = service(FakeHttpAdapter.fixed(200, {}));
      final remote = _FakeRemote()
        ..error = const UnAuthorizedException('Token expired');
      final repo = AuthRepositoryImpl(
        remote: remote,
        authService: auth,
        socialAuth: _FakeSocialAuth(),
      );
      await auth.startSession(_session);

      expect((await repo.logout()).isRight(), isTrue);
      expect(auth.isAuthenticated, isFalse);
      expect(await local.readSession(), isNull);
    },
  );

  test('repository: the launch switch gates configured social providers', () {
    final repo = AuthRepositoryImpl(
      remote: _FakeRemote(),
      authService: service(FakeHttpAdapter.fixed(200, {})),
      socialAuth: _FakeSocialAuth(),
    );
    for (final provider in SocialProvider.values) {
      expect(repo.isSocialAvailable(provider), AppConstants.socialLoginEnabled);
    }
  });

  test('repository: deleteAccount clears the session on success', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    final repo = AuthRepositoryImpl(
      remote: _FakeRemote(),
      authService: auth,
      socialAuth: _FakeSocialAuth(),
    );
    await auth.startSession(_session);

    expect(
      await repo.deleteAccount(),
      const Right<Exception, String>('Account deleted'),
    );
    expect(auth.isAuthenticated, isFalse);
    expect(await local.readSession(), isNull);
  });

  test('repository: a failed deleteAccount keeps the session', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    final remote = _FakeRemote()..error = const UnAuthorizedException('No');
    final repo = AuthRepositoryImpl(
      remote: remote,
      authService: auth,
      socialAuth: _FakeSocialAuth(),
    );
    await auth.startSession(_session);

    expect((await repo.deleteAccount()).isLeft(), isTrue);
    expect(auth.isAuthenticated, isTrue);
  });

  test('social login body sends idToken on both calls', () {
    const step1 = SocialLoginParams(
      provider: SocialProvider.apple,
      providerId: 'apple-1',
      idToken: 'id-token',
    );
    final first = SocialLoginRequestModel.fromEntity(
      step1,
      version: '1.0.0',
    ).toJson();
    expect(first['userType'], 'apple');
    expect(first['idToken'], 'id-token');
    expect(first['appleId'], 'apple-1');

    final signup = SocialLoginRequestModel.fromEntity(
      step1.withMobile('+15551234567', '123456'),
      version: '1.0.0',
    ).toJson();
    expect(signup['idToken'], 'id-token');
    expect(signup['otpToken'], 123456);

    final noToken = SocialLoginRequestModel.fromEntity(
      const SocialLoginParams(provider: SocialProvider.google, providerId: 'g'),
      version: '1.0.0',
    ).toJson();
    expect(noToken.containsKey('idToken'), isFalse);
  });
}
