import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/services/services.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/social_login_param.dart';
import 'package:customer_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:customer_lux_enroute/features/auth/presentation/bloc/social_sign_in/social_sign_in_cubit.dart';
import 'package:customer_lux_enroute/features/auth/presentation/screens/login_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

/// Only Apple is set up; the user cancels every provider sheet.
class _AppleOnlyRepository extends RecordingAuthRepository {
  final List<SocialProvider> opened = [];

  @override
  bool isSocialAvailable(SocialProvider provider) =>
      provider == SocialProvider.apple;

  @override
  Future<Either<Exception, SocialLoginParams?>> socialAccount(
    SocialProvider provider,
  ) async {
    opened.add(provider);
    return const Right(null);
  }
}

void main() {
  late _AppleOnlyRepository repo;

  setUp(() async {
    await setUpAuthScreens();
    repo = _AppleOnlyRepository();
    await getIt.unregister<SocialSignInCubit>();
    getIt.registerFactory(
      () => SocialSignInCubit(authUseCase: AuthUseCase(repo)),
    );
  });
  tearDown(getIt.reset);

  Future<void> tapButton(WidgetTester tester, Key key) async {
    await tester.pumpWidget(authApp(const LoginScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(key));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  List<String> messages() =>
      (getIt<BaseAlertService>() as SilentAlertService).messages;

  testWidgets('a configured provider opens its sign-in', (tester) async {
    await tapButton(tester, AuthWidgetKeys.loginAppleButton);
    expect(repo.opened, [SocialProvider.apple]);
    expect(messages(), isEmpty);
  });

  testWidgets('a provider without keys shows "Coming soon"', (tester) async {
    await tapButton(tester, AuthWidgetKeys.loginGoogleButton);
    expect(repo.opened, isEmpty);
    expect(messages(), hasLength(1));
  });
}
