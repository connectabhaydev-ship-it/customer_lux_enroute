import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/login_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/session_entity.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/sign_up_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_entity.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/verify_otp_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/repositories/auth_repository.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/verify_otp/verify_otp_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

const _session = SessionEntity(
  accessToken: 'a',
  refreshToken: 'r',
  user: UserEntity(id: '1', fullName: 'Alex', email: 'a@b.co'),
);

class _FakeRepo implements AuthRepository {
  Exception? error;

  Either<Exception, T> _result<T>(T value) =>
      error == null ? Right(value) : Left(error!);

  @override
  Future<Either<Exception, SessionEntity>> login(LoginParams params) async =>
      _result(_session);

  final verified = <VerifyOtpParams>[];
  final registered = <SignUpParams>[];

  @override
  Future<Either<Exception, SessionEntity>> signUp(SignUpParams params) async {
    registered.add(params);
    return _result(_session);
  }

  @override
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) async {
    verified.add(params);
    return _result('reset-token');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeRepo repo;
  setUp(() => repo = _FakeRepo());

  test(
    'LoginBloc: loading → success; error shows the message; cancel is silent',
    () async {
      final bloc = LoginBloc(authUseCase: AuthUseCase(repo));
      final states = <ApiStatus>[];
      final sub = bloc.stream.listen((s) => states.add(s.apiStatus));

      bloc.add(const LoginSubmitted(email: 'a@b.co', password: 'x'));
      await Future<void>.delayed(Duration.zero);
      expect(states, [ApiStatus.loading, ApiStatus.success]);

      repo.error = const BadRequestException('Wrong password');
      bloc.add(const LoginSubmitted(email: 'a@b.co', password: 'y'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.apiStatus, ApiStatus.error);
      expect(bloc.state.errorMessage, 'Wrong password');

      repo.error = const RequestCancelledException();
      bloc.add(const LoginSubmitted(email: 'a@b.co', password: 'z'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.apiStatus, ApiStatus.initial);
      expect(bloc.state.errorMessage, isNull);

      await sub.cancel();
      await bloc.close();
    },
  );

  test('VerifyOtpBloc: reset purpose returns the reset token', () async {
    final bloc = VerifyOtpBloc(authUseCase: AuthUseCase(repo))
      ..add(
        const VerifyOtpSubmitted(
          mobile: '+15551234567',
          otp: '1234',
          purpose: OtpPurpose.resetPassword,
        ),
      );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.apiStatus, ApiStatus.success);
    expect(bloc.state.otpToken, 'reset-token');
    await bloc.close();
  });

  test('VerifyOtpBloc: sign-up verifies, then registers with the otpToken; '
      'a failed register retries without re-verifying', () async {
    const signUp = SignUpParams(
      fullName: 'Alex',
      email: 'a@b.co',
      phone: '+15551234567',
      password: 'Secret#1',
    );
    const event = VerifyOtpSubmitted(
      mobile: '+15551234567',
      otp: '1234',
      purpose: OtpPurpose.signUp,
      signUp: signUp,
    );
    final bloc = VerifyOtpBloc(authUseCase: AuthUseCase(repo));

    // Register fails after a successful verify.
    repo.error = null;
    final failing = _FailingRegisterRepo(repo);
    final failingBloc = VerifyOtpBloc(authUseCase: AuthUseCase(failing))
      ..add(event);
    await Future<void>.delayed(Duration.zero);
    expect(failingBloc.state.apiStatus, ApiStatus.error);
    expect(failingBloc.state.otpToken, 'reset-token');
    failing.failRegister = false;
    failingBloc.add(event);
    await Future<void>.delayed(Duration.zero);
    expect(failingBloc.state.apiStatus, ApiStatus.success);
    expect(repo.verified, hasLength(1));
    await failingBloc.close();

    bloc.add(event);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.apiStatus, ApiStatus.success);
    expect(repo.registered.last.otpToken, 'reset-token');
    expect(repo.registered.last.email, 'a@b.co');
    await bloc.close();
  });
}

/// Delegates to [_FakeRepo], but `signUp` fails while [failRegister] is set.
class _FailingRegisterRepo implements AuthRepository {
  _FailingRegisterRepo(this._inner);

  final _FakeRepo _inner;
  bool failRegister = true;

  @override
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) =>
      _inner.verifyOtp(params);

  @override
  Future<Either<Exception, SessionEntity>> signUp(SignUpParams params) async =>
      failRegister
      ? const Left(BadRequestException('Mobile number already registered'))
      : _inner.signUp(params);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
