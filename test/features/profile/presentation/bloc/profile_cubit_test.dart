import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_entity.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/update_profile_param.dart';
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

  test('updateProfile saves and emits the merged user', () async {
    final c = cubit();
    await c.updateProfile(const UpdateProfileParams(fullName: 'New Name'));
    expect(profile.updates.single.fullName, 'New Name');
    expect(c.state.apiStatus, ApiStatus.success);
    expect(c.state.user?.fullName, 'New Name');
    expect(c.state.user?.email, 'test@example.com');
  });

  test('updatePhoto saves the photo on photoStatus only', () async {
    final c = cubit();
    await c.updatePhoto('p.jpg');
    expect(profile.photoPaths.single, 'p.jpg');
    expect(c.state.photoStatus, ApiStatus.success);
    expect(c.state.apiStatus, ApiStatus.initial);
    expect(c.state.user?.profilePic, 'https://x.co/p.jpg');
  });

  test('syncFromSession reads the stored user without the API', () async {
    final c = cubit();
    await auth.updateCurrentUser(
      const UserEntity(id: '', fullName: 'Saved Elsewhere', email: ''),
    );
    c.syncFromSession();
    expect(c.state.user?.fullName, 'Saved Elsewhere');
    expect(profile.calls, 0);
  });
}
