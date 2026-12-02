import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/trip_ride_summary.dart';
import '../widgets/trip_route_map.dart';
import 'trip_details_screen.dart';
import 'trip_history_screen.dart';

/// Cancel Ride / Cancelled Ride, driven by the trip's [TripStatus]:
/// - not cancelled: "Cancel this scheduled ride?" with "Keep my ride" (back)
///   and "Confirm Cancellation" (confirm dialog, then the cancelled view);
/// - cancelled: "This ride was cancelled" with "Back to past rides" pinned.
class CancelTripScreen extends StatelessWidget {
  const CancelTripScreen({required this.trip, super.key});

  final TripEntity trip;

  /// Cancel Ride, from trip details.
  static const String path = 'cancel';
  static const String routeName = '${TripDetailsScreen.routeName}/$path';

  /// Cancelled Ride, directly under Trip History so back returns to the list.
  static const String cancelledPath = 'cancelled';
  static const String cancelledRouteName =
      '${TripHistoryScreen.routeName}/$cancelledPath';

  bool get _cancelled => trip.status == TripStatus.cancelled;

  Future<void> _confirm(BuildContext context) async {
    if (!await confirmCancelRide(context) || !context.mounted) return;
    // TODO(trips): call the cancel-trip API first; show this on success.
    context.go(
      cancelledRouteName,
      extra: trip.copyWith(status: TripStatus.cancelled),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    return AppScaffold(
      key: TripHistoryWidgetKeys.cancelPage,
      appBar: AppAppBar(
        title: _cancelled ? l10n.kCancelledRide : l10n.kCancelRide,
      ),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSpacing.vGapSm,
          TripRouteMap(key: TripHistoryWidgetKeys.cancelMap, trip: trip),
          AppSpacing.vGapLg,
          Text(
            _cancelled ? l10n.kRideWasCancelled : l10n.kCancelRideTitle,
            key: TripHistoryWidgetKeys.cancelTitleText,
            style: text.headlineSmall,
          ),
          AppSpacing.vGapSm,
          Text(
            // TODO(trips): show the cancellation fee once the API returns it.
            _cancelled ? l10n.kNoCancellationCharge : l10n.kCancelRideSubtitle,
            key: TripHistoryWidgetKeys.cancelSubtitleText,
            style: text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          AppSpacing.vGapMd,
          TripRideSummary(
            trip: trip,
            vehicleKey: TripHistoryWidgetKeys.cancelVehicleRow,
            routeKey: TripHistoryWidgetKeys.cancelRouteBox,
          ),
          AppSpacing.vGapLg,
          if (!_cancelled) ...[
            AppButton.primary(
              key: TripHistoryWidgetKeys.cancelKeepRideButton,
              label: l10n.kKeepMyRide,
              onPressed: () => context.pop(),
            ),
            AppSpacing.vGapMd,
            AppButton.secondary(
              key: TripHistoryWidgetKeys.cancelConfirmButton,
              label: l10n.kConfirmCancellation,
              onPressed: () => _confirm(context),
            ),
            AppSpacing.vGapLg,
          ],
        ],
      ),
      bottomAction: _cancelled
          ? AppButton.primary(
              key: TripHistoryWidgetKeys.cancelBackToPastButton,
              label: l10n.kBackToPastRides,
              onPressed: () =>
                  context.go(TripHistoryScreen.location(TripHistoryTab.past)),
            )
          : null,
    );
  }
}
