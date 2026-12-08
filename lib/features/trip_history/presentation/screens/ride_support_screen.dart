import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import 'trip_details_screen.dart';

/// Ride Support ("How can we help?"), from the trip details ⋮ menu: one
/// [AppTile] per [RideSupportTopic], "Back to trip details" pinned.
class RideSupportScreen extends StatelessWidget {
  const RideSupportScreen({required this.trip, super.key});

  /// The trip the request is about (its booking reference goes with it).
  final TripEntity trip;

  static const String path = 'support';
  static const String routeName = '${TripDetailsScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: TripHistoryWidgetKeys.supportPage,
      appBar: AppAppBar(title: l10n.kRideSupport),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSpacing.vGapMd,
          Text(
            l10n.kHowCanWeHelp,
            key: TripHistoryWidgetKeys.supportTitleText,
            style: context.text.headlineSmall,
          ),
          AppSpacing.vGapLg,
          for (final topic in RideSupportTopic.values) ...[
            AppTile(
              key: TripHistoryWidgetKeys.supportTopicTile(topic.name),
              shape: AppTileShape.card,
              title: topic.title(l10n),
              subtitle: topic.description(l10n),
              // TODO(support): open the support request for [trip] + topic.
              onTap: () {},
            ),
            AppSpacing.vGapMd,
          ],
        ],
      ),
      bottomAction: AppButton.primary(
        key: TripHistoryWidgetKeys.supportBackButton,
        label: l10n.kBackToTripDetails,
        onPressed: () => context.pop(),
      ),
    );
  }
}
