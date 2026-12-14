import 'package:customer_lux_enroute/core/design_system/design_system.dart';
import 'package:customer_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:customer_lux_enroute/features/profile/presentation/widgets/profile_header.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpHeader(WidgetTester tester, double textScale) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppLightTheme.theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Column(
            children: [
              ProfileHeader(title: 'Profile'),
              ProfileAvatarBand(),
            ],
          ),
        ),
      );

  testWidgets('title row has the tab app bar height', (tester) async {
    await pumpHeader(tester, 1);
    expect(
      tester.getTopLeft(find.byKey(ProfileWidgetKeys.avatarImage)).dy,
      AppSizes.tabAppBarHeight + AppSpacing.lg,
    );
  });

  testWidgets('title is not cut off at very large text', (tester) async {
    await pumpHeader(tester, 3);
    final title = tester.renderObject<RenderParagraph>(find.text('Profile'));
    expect(title.size.height, title.getMaxIntrinsicHeight(title.size.width));
    expect(tester.takeException(), isNull);
  });
}
