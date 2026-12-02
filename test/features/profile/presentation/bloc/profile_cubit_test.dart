import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/profile_use_case.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/profile/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_test_harness.dart';

void main() {
  late RecordingAuthRepository auth;
  late FakeProfileRepository profile;

  ProfileCubit cubit() => ProfileCubit(
    profileUseCase: ProfileUseCase(profile),
    authUseCase: AuthUseCase(auth),
  );

  setUp(() {
    auth = RecordingAuthRepository();
    profile = FakeProfileRepository(auth);
  });

  test('load skips the API when a user is stored', () async {
    await cubit().load();
    expect(profile.calls, 0);
  });

  test('refresh always calls the API', () async {
    await cubit().refresh();
    expect(profile.calls, 1);
  });
}
