import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/enums/enums.dart';
import 'package:customer_lux_enroute/core/localization/localization.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/core/widgets/widgets.dart';
import 'package:customer_lux_enroute/features/auth/domain/entities/user_entity.dart';
import 'package:customer_lux_enroute/features/profile/domain/entities/payment_method_entity.dart';
import 'package:customer_lux_enroute/features/profile/domain/use_cases/card_use_case.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/payment_methods/payment_methods_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/bloc/profile/profile_cubit.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/card_details_screen.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/change_password_screen.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/payment_screen.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/personal_details_screen.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/profile_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import '../../../support/auth_test_harness.dart';

void main() {
  late RecordingAuthRepository auth;

  setUp(() async => auth = await setUpAuthScreens());
  tearDown(getIt.reset);

  testWidgets('ProfileWidgetKeys are wired', (tester) async {
    await tester.pumpWidget(
      authApp(
        BlocProvider(
          create: (_) => getIt<ProfileCubit>(),
          child: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final key in [
      ProfileWidgetKeys.page,
      ProfileWidgetKeys.scrollView,
      ProfileWidgetKeys.avatarImage,
      ProfileWidgetKeys.nameText,
      ProfileWidgetKeys.emailText,
      // TODO(next-phase): add messagesTile and messagesUnreadBadge back
      // when the Messages tile is shown again.
      ProfileWidgetKeys.personalDetailsTile,
      ProfileWidgetKeys.changePasswordTile,
      ProfileWidgetKeys.paymentTile,
      ProfileWidgetKeys.disclaimerTile,
      ProfileWidgetKeys.termsTile,
      ProfileWidgetKeys.privacyPolicyTile,
      ProfileWidgetKeys.refundPolicyTile,
      ProfileWidgetKeys.copyrightTile,
      ProfileWidgetKeys.helpTile,
      ProfileWidgetKeys.deleteAccountTile,
      ProfileWidgetKeys.logoutButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('Change Password is hidden for a social sign-in', (tester) async {
    auth.currentUser = auth.currentUser?.signedInWith(SocialProvider.apple);
    await tester.pumpWidget(
      authApp(
        BlocProvider(
          create: (_) => getIt<ProfileCubit>(),
          child: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ProfileWidgetKeys.personalDetailsTile), findsOneWidget);
    expect(find.byKey(ProfileWidgetKeys.changePasswordTile), findsNothing);
  });

  for (final row in [
    ProfileWidgetKeys.deleteAccountTile,
    ProfileWidgetKeys.logoutButton,
  ]) {
    testWidgets('$row asks for confirmation; close dismisses', (tester) async {
      await tester.pumpWidget(
        authApp(
          BlocProvider(
            create: (_) => getIt<ProfileCubit>(),
            child: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(row));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(row));
      await tester.pumpAndSettle();
      expect(find.byKey(CommonWidgetKeys.dialog), findsOneWidget);
      expect(find.byKey(CommonWidgetKeys.dialogConfirmButton), findsOneWidget);
      await tester.tap(find.byKey(CommonWidgetKeys.closeButton));
      await tester.pumpAndSettle();
      expect(find.byKey(CommonWidgetKeys.dialog), findsNothing);
    });
  }

  testWidgets('Change password keys are wired', (tester) async {
    await tester.pumpWidget(authApp(const ChangePasswordScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      ProfileWidgetKeys.changePasswordPage,
      ProfileWidgetKeys.changePasswordCurrentField,
      ProfileWidgetKeys.changePasswordNewField,
      ProfileWidgetKeys.changePasswordConfirmField,
      ProfileWidgetKeys.changePasswordCurrentToggle,
      ProfileWidgetKeys.changePasswordNewToggle,
      ProfileWidgetKeys.changePasswordConfirmToggle,
      ProfileWidgetKeys.changePasswordSaveButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  const fields = [
    ProfileWidgetKeys.personalDetailsAvatarImage,
    ProfileWidgetKeys.personalDetailsNameField,
    ProfileWidgetKeys.personalDetailsEmailField,
    ProfileWidgetKeys.personalDetailsPhoneField,
  ];
  final modes = <(bool, List<Key>, List<Key>)>[
    (
      false,
      [
        ProfileWidgetKeys.personalDetailsPage,
        ProfileWidgetKeys.personalDetailsEditButton,
      ],
      [
        ProfileWidgetKeys.editProfileSaveButton,
        ProfileWidgetKeys.editProfileEmailChangeButton,
        ProfileWidgetKeys.editProfilePhoneChangeButton,
        CommonWidgetKeys.avatarEditButton,
      ],
    ),
    (
      true,
      [
        ProfileWidgetKeys.editProfilePage,
        ProfileWidgetKeys.editProfileSaveButton,
        ProfileWidgetKeys.editProfileEmailChangeButton,
        ProfileWidgetKeys.editProfilePhoneChangeButton,
        CommonWidgetKeys.avatarEditButton,
      ],
      [ProfileWidgetKeys.personalDetailsEditButton],
    ),
  ];
  for (final (editing, present, absent) in modes) {
    testWidgets('Personal details keys are wired (editing: $editing)', (
      tester,
    ) async {
      await tester.pumpWidget(authApp(PersonalDetailsScreen(editing: editing)));
      await tester.pumpAndSettle();
      for (final key in [...present, ...fields]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
      }
      for (final key in absent) {
        expect(find.byKey(key), findsNothing, reason: '$key');
      }
      expect(find.text('Test User'), findsOneWidget);
    });
  }

  for (final (key, filled) in [
    (ProfileWidgetKeys.personalDetailsNameField, false),
    (ProfileWidgetKeys.personalDetailsEmailField, false),
    (ProfileWidgetKeys.personalDetailsPhoneField, false),
    (ProfileWidgetKeys.personalDetailsNameField, true),
    (ProfileWidgetKeys.personalDetailsEmailField, true),
    (ProfileWidgetKeys.personalDetailsPhoneField, true),
  ]) {
    testWidgets('tapping $key opens Edit Profile only when empty '
        '(filled: $filled)', (tester) async {
      auth.currentUser = UserEntity(
        id: '1',
        fullName: filled ? 'Test User' : '',
        email: filled ? 'test@example.com' : '',
        phone: filled ? '+12025550123' : null,
      );
      final router = GoRouter(
        initialLocation: PersonalDetailsScreen.routeName,
        routes: [
          GoRoute(
            path: PersonalDetailsScreen.routeName,
            builder: (_, _) => const PersonalDetailsScreen(),
            routes: [
              GoRoute(
                path: PersonalDetailsScreen.editPath,
                builder: (_, state) => PersonalDetailsScreen(
                  editing: true,
                  initialField: state.extra as ProfileField?,
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppLightTheme.theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      // Empty: looks active (no grey fill). Filled: greyed out, view-only.
      final field = tester.widget<CustomFormField>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(CustomFormField),
        ),
      );
      expect(field.enabled, !filled);
      expect(field.readOnly, isFalse);
      await tester.tap(find.byKey(key), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        find.byKey(ProfileWidgetKeys.editProfilePage),
        filled ? findsNothing : findsOneWidget,
      );
      if (filled) return;
      // The tapped field is ready to type in: email / phone in their dialog.
      final input = switch (key) {
        ProfileWidgetKeys.personalDetailsEmailField =>
          ProfileWidgetKeys.changeContactEmailField,
        ProfileWidgetKeys.personalDetailsPhoneField =>
          ProfileWidgetKeys.changeContactPhoneField,
        _ => key,
      };
      final editable = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(input),
          matching: find.byType(EditableText),
        ),
      );
      expect(editable.focusNode.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    });
  }

  Future<void> openDialog(WidgetTester tester, Key changeButton) async {
    await tester.pumpWidget(
      authApp(const PersonalDetailsScreen(editing: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(changeButton));
    await tester.pumpAndSettle();
    expect(find.byKey(ProfileWidgetKeys.changeContactDialog), findsOneWidget);
  }

  testWidgets('Save Changes is disabled until the name changes', (
    tester,
  ) async {
    await tester.pumpWidget(
      authApp(const PersonalDetailsScreen(editing: true)),
    );
    await tester.pumpAndSettle();
    AppButton save() => tester.widget<AppButton>(
      find.byKey(ProfileWidgetKeys.editProfileSaveButton),
    );
    expect(save().onPressed, isNull);
    await tester.enterText(
      find.byKey(ProfileWidgetKeys.personalDetailsNameField),
      'New Name',
    );
    await tester.pump();
    expect(save().onPressed, isNotNull);
  });

  testWidgets('Change email sheet keys are wired (email → code)', (
    tester,
  ) async {
    await openDialog(tester, ProfileWidgetKeys.editProfileEmailChangeButton);
    for (final key in [
      ProfileWidgetKeys.changeContactEmailField,
      ProfileWidgetKeys.changeContactSendCodeButton,
      ProfileWidgetKeys.changeContactCloseButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    await tester.enterText(
      find.byKey(ProfileWidgetKeys.changeContactEmailField),
      'new@example.com',
    );
    await tester.tap(find.byKey(ProfileWidgetKeys.changeContactSendCodeButton));
    await tester.pumpAndSettle();
    for (final key in [
      ProfileWidgetKeys.changeContactOtpField,
      ProfileWidgetKeys.changeContactVerifyButton,
      ProfileWidgetKeys.changeContactEditNumberLink,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  testWidgets('Change phone sheet keys are wired (number → code)', (
    tester,
  ) async {
    await openDialog(tester, ProfileWidgetKeys.editProfilePhoneChangeButton);
    expect(
      find.byKey(ProfileWidgetKeys.changeContactPhoneField),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(ProfileWidgetKeys.changeContactPhoneField),
      '5551234567',
    );
    await tester.tap(find.byKey(ProfileWidgetKeys.changeContactSendCodeButton));
    await tester.pumpAndSettle();
    for (final key in [
      ProfileWidgetKeys.changeContactOtpField,
      ProfileWidgetKeys.changeContactVerifyButton,
      ProfileWidgetKeys.changeContactEditNumberLink,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    await tester.tap(find.byKey(ProfileWidgetKeys.changeContactEditNumberLink));
    await tester.pumpAndSettle();
    expect(
      find.byKey(ProfileWidgetKeys.changeContactPhoneField),
      findsOneWidget,
    );
  });

  group('Payment', () {
    const card = PaymentMethodEntity(
      id: 'c1',
      maskedCard: '**** **** **** 1234',
    );

    const defaultCard = PaymentMethodEntity(
      id: 'c0',
      maskedCard: '**** **** **** 0000',
      isDefault: true,
    );

    testWidgets('keys are wired; long press → remove asks, confirm removes', (
      tester,
    ) async {
      getIt.registerFactory(
        () => PaymentMethodsCubit(
          cardUseCase: CardUseCase(
            FakeCardRepository(const [defaultCard, card]),
          ),
        ),
      );
      await tester.pumpWidget(authApp(const PaymentScreen()));
      await tester.pumpAndSettle();
      for (final key in [
        ProfileWidgetKeys.paymentPage,
        ProfileWidgetKeys.paymentAddButton,
        ProfileWidgetKeys.paymentCardTile(card.id),
        ProfileWidgetKeys.paymentCardDefaultChip(defaultCard.id),
      ]) {
        expect(find.byKey(key), findsOneWidget, reason: '$key');
      }
      expect(
        find.byKey(ProfileWidgetKeys.paymentCardDefaultChip(card.id)),
        findsNothing,
      );
      await tester.tap(
        find.byKey(ProfileWidgetKeys.paymentCardMoreButton(card.id)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(ProfileWidgetKeys.paymentCardSetDefaultItem(card.id)),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(ProfileWidgetKeys.paymentCardDeleteButton(card.id)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(CommonWidgetKeys.dialogConfirmButton));
      await tester.pumpAndSettle();
      expect(
        find.byKey(ProfileWidgetKeys.paymentCardTile(card.id)),
        findsNothing,
      );
      expect(
        find.byKey(ProfileWidgetKeys.paymentCardTile(defaultCard.id)),
        findsOneWidget,
      );
    });

    testWidgets('tile shows funding, hides holder and expiry', (tester) async {
      getIt.registerFactory(
        () => PaymentMethodsCubit(
          cardUseCase: CardUseCase(
            FakeCardRepository(const [
              PaymentMethodEntity(
                id: 'c3',
                maskedCard: '**** 4242',
                scheme: CardScheme.visa,
                funding: CardFunding.credit,
                holderName: 'Jane Doe',
                expiryMonth: 3,
                expiryYear: 2020,
              ),
            ]),
          ),
        ),
      );
      await tester.pumpWidget(authApp(const PaymentScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Visa · Credit'), findsOneWidget);
      expect(find.text('Jane Doe'), findsNothing);
      expect(find.text('Expired 03-2020'), findsNothing);
    });

    testWidgets('empty list shows the empty state keys', (tester) async {
      getIt.registerFactory(
        () =>
            PaymentMethodsCubit(cardUseCase: CardUseCase(FakeCardRepository())),
      );
      await tester.pumpWidget(authApp(const PaymentScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(ProfileWidgetKeys.paymentEmptyState), findsOneWidget);
      expect(
        find.byKey(ProfileWidgetKeys.paymentEmptyAddButton),
        findsOneWidget,
      );
      expect(find.byKey(ProfileWidgetKeys.paymentAddButton), findsNothing);
    });
  });

  group('Card details', () {
    const saved = PaymentMethodEntity(
      id: 'c1',
      maskedCard: '**** **** **** 3456',
      holderName: 'Cameron Williamson',
      expiryMonth: 12,
      expiryYear: 2030,
    );
    const fields = [
      ProfileWidgetKeys.cardDetailsNumberField,
      ProfileWidgetKeys.cardDetailsHolderNameField,
      ProfileWidgetKeys.cardDetailsExpiryField,
      ProfileWidgetKeys.cardDetailsCvvField,
    ];
    final modes = <(String, CardDetailsScreen, List<Key>, List<Key>)>[
      (
        'add',
        const CardDetailsScreen(),
        [ProfileWidgetKeys.addCardPage, ProfileWidgetKeys.addCardSubmitButton],
        [ProfileWidgetKeys.cardDetailsEditButton],
      ),
      (
        'view',
        const CardDetailsScreen(card: saved),
        [
          ProfileWidgetKeys.cardDetailsPage,
          ProfileWidgetKeys.cardDetailsEditButton,
        ],
        [
          ProfileWidgetKeys.addCardSubmitButton,
          ProfileWidgetKeys.editCardSaveButton,
        ],
      ),
      (
        'edit',
        const CardDetailsScreen(card: saved, editing: true),
        [ProfileWidgetKeys.editCardPage, ProfileWidgetKeys.editCardSaveButton],
        [ProfileWidgetKeys.cardDetailsEditButton],
      ),
    ];
    for (final (mode, screen, present, absent) in modes) {
      testWidgets('keys are wired ($mode)', (tester) async {
        await tester.pumpWidget(authApp(screen));
        await tester.pumpAndSettle();
        for (final key in [...present, ...fields]) {
          expect(find.byKey(key), findsOneWidget, reason: '$key');
        }
        for (final key in absent) {
          expect(find.byKey(key), findsNothing, reason: '$key');
        }
      });
    }

    testWidgets('saved card shows masked number, name and expiry', (
      tester,
    ) async {
      await tester.pumpWidget(authApp(const CardDetailsScreen(card: saved)));
      await tester.pumpAndSettle();
      expect(find.text('xxxx-xxxx-xxxx-3456'), findsOneWidget);
      expect(find.text('Cameron Williamson'), findsOneWidget);
      expect(find.text('12-2030'), findsOneWidget);
    });

    testWidgets('add: empty submit shows errors', (tester) async {
      await tester.pumpWidget(authApp(const CardDetailsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ProfileWidgetKeys.addCardSubmitButton));
      await tester.pumpAndSettle();
      expect(find.text('Card number is required'), findsOneWidget);
      expect(find.text('CVV is required'), findsOneWidget);
    });
  });
}
