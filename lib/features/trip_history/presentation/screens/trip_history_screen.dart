import 'package:flutter/material.dart';

import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';

/// Trip History tab of the dashboard. Empty until the feature is built.
class TripHistoryScreen extends StatelessWidget {
  const TripHistoryScreen({super.key});

  static const String routeName = '/trip-history';

  @override
  Widget build(BuildContext context) => const AppScaffold(
    key: TripHistoryWidgetKeys.page,
    body: SizedBox.shrink(),
  );
}
