import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/network/network.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/resend_otp_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/verify_otp_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/profile_use_case.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/change_contact/change_contact_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_test_harness.dart';

void main() {
  late OtpAuthRepository auth;
  late FakeProfileRepository profile;

  ChangeContactCubit cubit() => ChangeContactCubit(
    profileUseCase: ProfileUseCase(profile),
    authUseCase: AuthUseCase(auth),
  );

  setUp(() {
    auth = OtpAuthRepository();
    profile = FakeProfileRepository(auth);
  });

  test('email: sendCode → verifyCode saves it with the otpToken', () async {
    final c = cubit();
    await c.sendCode(OtpChannel.email, ' new@example.com ');
    final send = auth.otpCalls.single as ResendOtpParams;
    expect(send.email, 'new@example.com');
    expect(send.mobile, isNull);
    expect(auth.availabilityChecks.single, same(send));
    expect(c.state.step, ContactChangeStep.verifyCode);
    expect(profile.updates, isEmpty);

    await c.verifyCode('1234');
    final verify = auth.otpCalls.last as VerifyOtpParams;
    expect(verify.email, 'new@example.com');
    expect(verify.purpose, OtpPurpose.updateUser);
    expect(profile.updates.single.email, 'new@example.com');
    expect(profile.updates.single.mobile, isNull);
    expect(profile.updates.single.otpToken, '4321');
    expect(c.state.apiStatus, ApiStatus.success);
    expect(auth.currentUser?.email, 'new@example.com');
  });

  test('phone: sendCode → verifyCode saves it with the otpToken', () async {
    final c = cubit();
    await c.sendCode(OtpChannel.phone, '+15551112222');
    expect(c.state.step, ContactChangeStep.verifyCode);
    expect(c.state.codeSentMessage, 'Code sent');
    expect(profile.updates, isEmpty);

    await c.verifyCode('1234');
    final verify = auth.otpCalls.last as VerifyOtpParams;
    expect(verify.purpose, OtpPurpose.updateUser);
    expect(verify.mobile, '+15551112222');
    expect(profile.updates.single.mobile, '+15551112222');
    expect(profile.updates.single.otpToken, '4321');
    expect(c.state.apiStatus, ApiStatus.success);
    expect(auth.currentUser?.phone, '+15551112222');
  });

  test('editValue goes back to the value step', () async {
    final c = cubit();
    await c.sendCode(OtpChannel.phone, '+15551112222');
    c.editValue();
    expect(c.state.step, ContactChangeStep.enterValue);
    expect(c.state.value, isNull);
  });
}
