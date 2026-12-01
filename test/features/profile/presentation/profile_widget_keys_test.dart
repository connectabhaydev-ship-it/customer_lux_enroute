import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/personal_details_screen.dart';
import 'package:customer_lux_enroute/features/profile/presentation/screens/profile_screen.dart';
import 'package:customer_lux_enroute/injection_container.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  testWidgets('ProfileWidgetKeys are wired', (tester) async {
    await tester.pumpWidget(authApp(const ProfileScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      ProfileWidgetKeys.page,
      ProfileWidgetKeys.avatarImage,
      ProfileWidgetKeys.nameText,
      ProfileWidgetKeys.emailText,
      ProfileWidgetKeys.personalDetailsTile,
      ProfileWidgetKeys.changePasswordTile,
      ProfileWidgetKeys.paymentTile,
      ProfileWidgetKeys.deleteAccountTile,
      ProfileWidgetKeys.logoutButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
  });

  for (final row in [
    ProfileWidgetKeys.deleteAccountTile,
    ProfileWidgetKeys.logoutButton,
  ]) {
    testWidgets('$row asks for confirmation; close dismisses', (tester) async {
      await tester.pumpWidget(authApp(const ProfileScreen()));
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
      [ProfileWidgetKeys.editProfileSaveButton],
    ),
    (
      true,
      [
        ProfileWidgetKeys.editProfilePage,
        ProfileWidgetKeys.editProfileSaveButton,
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
}
