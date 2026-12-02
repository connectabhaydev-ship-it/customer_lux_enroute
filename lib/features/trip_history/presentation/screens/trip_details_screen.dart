import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/trip_entity.dart';
import '../widgets/trip_date_time.dart';
import '../widgets/trip_ride_summary.dart';
import '../widgets/trip_route_map.dart';
import '../widgets/trip_section.dart';
import '../widgets/trip_status_label.dart';
import 'cancel_trip_screen.dart';
import 'ride_support_screen.dart';
import 'trip_history_screen.dart';
import 'trip_receipt_screen.dart';

/// Trip details: route map, pickup time and status, vehicle, route and the
/// actions for the trip's [TripStatus] (pending → notice banner, upcoming →
/// "Cancel Ride", completed → amount paid, receipt and "Book this route again").
class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({required this.trip, super.key});

  final TripEntity trip;

  static const String path = 'details';
  static const String routeName = '${TripHistoryScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    return AppScaffold(
      key: TripHistoryWidgetKeys.detailsPage,
      appBar: AppAppBar(
        title: l10n.kTripDetails,
        actions: [
          AppMoreMenu(
            buttonKey: TripHistoryWidgetKeys.detailsMoreButton,
            items: [
              if (trip.status == TripStatus.completed)
                AppMenuItem(
                  key: TripHistoryWidgetKeys.detailsViewReceiptMenuItem,
                  label: l10n.kViewReceipt,
                  onTap: () =>
                      context.push(TripReceiptScreen.routeName, extra: trip),
                ),
              AppMenuItem(
                key: TripHistoryWidgetKeys.detailsGetHelpMenuItem,
                label: l10n.kGetHelpWithRide,
                onTap: () =>
                    context.push(RideSupportScreen.routeName, extra: trip),
              ),
            ],
          ),
        ],
      ),
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSpacing.vGapSm,
          TripRouteMap(key: TripHistoryWidgetKeys.detailsMap, trip: trip),
          AppSpacing.vGapMd,
          TripSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tripDateTime(context, trip),
                  key: TripHistoryWidgetKeys.detailsDateTimeText,
                  style: text.titleMedium,
                ),
                AppSpacing.vGapXs,
                TripStatusLabel(
                  key: TripHistoryWidgetKeys.detailsStatusLabel,
                  status: trip.status,
                  style: text.titleMedium,
                ),
              ],
            ),
          ),
          AppSpacing.vGapMd,
          TripRideSummary(
            trip: trip,
            vehicleKey: TripHistoryWidgetKeys.detailsVehicleRow,
            routeKey: TripHistoryWidgetKeys.detailsRouteBox,
          ),
          if (trip.status == TripStatus.driverPending) ...[
            AppSpacing.vGapMd,
            AppInfoBanner(
              key: TripHistoryWidgetKeys.detailsPendingBanner,
              title: l10n.kDriverAssignmentPending,
              message: l10n.kDriverAssignmentPendingMessage,
            ),
          ],
          if (trip.status.isUpcoming) ...[
            AppSpacing.vGapLg,
            AppButton.destructive(
              key: TripHistoryWidgetKeys.detailsCancelRideButton,
              label: l10n.kCancelRide,
              onPressed: () =>
                  context.push(CancelTripScreen.routeName, extra: trip),
            ),
          ],
          if (trip.status == TripStatus.completed) ...[
            if (trip.amountPaid case final paid?) ...[
              AppSpacing.vGapLg,
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.kAmountPaid, style: text.titleMedium),
                  ),
                  Text(
                    CurrencyUtils.format(paid, currencyCode: trip.currencyCode),
                    key: TripHistoryWidgetKeys.detailsAmountPaidText,
                    style: text.headlineSmall,
                  ),
                ],
              ),
            ],
            AppSpacing.vGapLg,
            AppButton.primary(
              key: TripHistoryWidgetKeys.detailsBookAgainButton,
              label: l10n.kBookRouteAgain,
              // TODO(trips): start a booking with this route.
              onPressed: () {},
            ),
          ],
          AppSpacing.vGapLg,
        ],
      ),
    );
  }
}
