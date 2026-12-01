import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/login_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/otp_purpose.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/session_entity.dart';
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

  @override
  Future<Either<Exception, SessionEntity>> verifyEmail(
    VerifyOtpParams params,
  ) async => _result(_session);

  @override
  Future<Either<Exception, String>> verifyResetOtp(
    VerifyOtpParams params,
  ) async => _result('reset-token');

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
          email: 'a@b.co',
          otp: '123456',
          purpose: OtpPurpose.resetPassword,
        ),
      );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.apiStatus, ApiStatus.success);
    expect(bloc.state.resetToken, 'reset-token');
    await bloc.close();
  });
}
