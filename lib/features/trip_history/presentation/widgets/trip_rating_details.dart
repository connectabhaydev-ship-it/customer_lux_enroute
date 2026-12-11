import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../rating/domain/entities/ride_rating.dart';

/// Trip Details' "Your Rating" section: the stars the rider gave the driver,
/// then the feedback they picked and their comments, if any.
class TripRatingDetails extends StatelessWidget {
  const TripRatingDetails({required this.rating, super.key});

  final RideRating rating;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final highlights = rating.highlights;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSpacing.vGapLg,
        Text(l10n.kYourRating, style: context.text.titleMedium),
        AppSpacing.vGapMd,
        AppSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDetailRow(
                key: TripHistoryWidgetKeys.detailsRatingRow,
                label: l10n.kRating,
                value: l10n.kRateStars(rating.rating.round()),
              ),
              if (highlights.isNotEmpty) ...[
                AppSpacing.vGapSmd,
                AppDetailRow(
                  key: TripHistoryWidgetKeys.detailsRatingHighlightsRow,
                  label: l10n.kRatingHighlights,
                  value: highlights.join(' ${AppStrings.dotSeparator} '),
                ),
              ],
              if (rating.remarks case final remarks?) ...[
                AppSpacing.vGapSmd,
                AppDetailRow(
                  key: TripHistoryWidgetKeys.detailsRatingCommentsRow,
                  label: l10n.kRatingComments,
                  value: remarks,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
