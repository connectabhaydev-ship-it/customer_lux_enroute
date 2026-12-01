import 'package:flutter/material.dart';

import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// Home tab of the dashboard. Empty until the Home feature is built.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  @override
  Widget build(BuildContext context) =>
      const AppScaffold(key: HomeWidgetKeys.page, body: SizedBox.shrink());
}
