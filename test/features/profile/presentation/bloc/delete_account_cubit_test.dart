import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/delete_account/delete_account_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_test_harness.dart';

class _DeleteRepo extends RecordingAuthRepository {
  _DeleteRepo(this.result);

  final Either<Exception, String> result;
  int deleteCalls = 0;

  @override
  Future<Either<Exception, String>> deleteAccount() async {
    deleteCalls++;
    return result;
  }
}

void main() {
  test('deleteAccount succeeds with the server message', () async {
    final repo = _DeleteRepo(const Right('Account deleted'));
    final cubit = DeleteAccountCubit(authUseCase: AuthUseCase(repo));
    await cubit.deleteAccount();
    expect(repo.deleteCalls, 1);
    expect(cubit.state.apiStatus, ApiStatus.success);
    expect(cubit.state.successMessage, 'Account deleted');
  });

  test('a failure shows its message', () async {
    final repo = _DeleteRepo(Left(Exception('Server down')));
    final cubit = DeleteAccountCubit(authUseCase: AuthUseCase(repo));
    await cubit.deleteAccount();
    expect(cubit.state.apiStatus, ApiStatus.error);
    expect(cubit.state.errorMessage, contains('Server down'));
  });
}
