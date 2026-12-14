import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../booking/presentation/widgets/fare_breakdown_card.dart';
import '../../../rating/presentation/screens/rate_driver_screen.dart';
import '../../domain/entities/trip_entity.dart';
import '../widgets/trip_cancellation_charges.dart';
import '../widgets/trip_date_time.dart';
import '../widgets/trip_driver_header.dart';
import '../widgets/trip_extra_details.dart';
import '../widgets/trip_payment_details.dart';
import '../widgets/trip_rating_details.dart';
import '../widgets/trip_ride_summary.dart';
import '../widgets/trip_route_map.dart';
import '../widgets/trip_status_label.dart';
import 'active_ride_screen.dart';
import 'cancel_trip_screen.dart';
import 'ride_support_screen.dart';
import 'trip_history_screen.dart';
import 'trip_receipt_screen.dart';

/// Trip details: route map, pickup time, status and ride times (arrived,
/// started, ended), the driver, vehicle, route, the booking code, date and
/// choices, notes, fare breakdown (cancelled: the booked fare,
/// then the fee in its own section), payment card and payment /
/// refund statuses (who cancelled, under the status), the tip and the
/// rider's rating, and the actions for
/// the trip's [TripStatus] (pending → notice banner, driver assigned → on
/// trip → "Go to Ride" (Active Ride), upcoming → "Cancel Ride", completed → receipt and "Rate your driver" until rated or skipped).
class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({required this.trip, super.key});

  final TripEntity trip;

  static const String path = 'details';
  static const String routeName = '${TripHistoryScreen.routeName}/$path';

  // TODO(trip-details-menu): the more menu (receipt, get help) is hidden
  // for now; set to true to show it again.
  static const bool _showMoreMenu = false;

  /// Booking code, date or any booking choice to list.
  bool get _hasDetails =>
      (trip.ticketId?.isNotEmpty ?? false) ||
      trip.createdAt != null ||
      trip.hasExtras;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    return AppScaffold(
      key: TripHistoryWidgetKeys.detailsPage,
      appBar: AppAppBar(
        title: l10n.kTripDetails,
        actions: [
          if (_showMoreMenu)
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
          TripRouteMap(key: TripHistoryWidgetKeys.detailsMap, trip: trip),
          AppSpacing.vGapMd,
          AppSectionCard(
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
                  overdue: trip.showsOverdue,
                  overdueKey: TripHistoryWidgetKeys.detailsOverdueBadge,
                ),
                if (trip.driverArrivedAt case final at?) ...[
                  AppSpacing.vGapSmd,
                  AppDetailRow(
                    key: TripHistoryWidgetKeys.detailsDriverArrivedRow,
                    label: l10n.kDriverArrived,
                    value: context.pickupDateTime(at),
                  ),
                ],
                if (trip.rideStartedAt case final at?) ...[
                  AppSpacing.vGapSmd,
                  AppDetailRow(
                    key: TripHistoryWidgetKeys.detailsRideStartedRow,
                    label: l10n.kRideStarted,
                    value: context.pickupDateTime(at),
                  ),
                ],
                if (trip.rideEndedAt case final at?) ...[
                  AppSpacing.vGapSmd,
                  AppDetailRow(
                    key: TripHistoryWidgetKeys.detailsRideEndedRow,
                    label: l10n.kRideEnded,
                    value: context.pickupDateTime(at),
                  ),
                ],
                if (trip.status == TripStatus.cancelled) ...[
                  if (trip.cancelledBy case final by?) ...[
                    AppSpacing.vGapSmd,
                    AppDetailRow(
                      key: TripHistoryWidgetKeys.detailsCancelledByRow,
                      label: l10n.kCancelledBy,
                      value: by.label(l10n),
                    ),
                  ],
                  if (trip.cancelledAt case final at?) ...[
                    AppSpacing.vGapSmd,
                    AppDetailRow(
                      key: TripHistoryWidgetKeys.detailsCancelledAtRow,
                      label: l10n.kCancelledOn,
                      value: context.pickupDateTime(at),
                    ),
                  ],
                  if (trip.cancellationReason case final reason?
                      when reason.isNotEmpty) ...[
                    AppSpacing.vGapSmd,
                    AppDetailRow(
                      key: TripHistoryWidgetKeys.detailsCancellationReasonRow,
                      label: l10n.kCancellationReason,
                      value: reason,
                    ),
                  ],
                ],
              ],
            ),
          ),
          AppSpacing.vGapMd,
          if (trip.driver case final driver?) ...[
            AppSectionCard(
              child: TripDriverHeader(
                key: TripHistoryWidgetKeys.detailsDriverHeader,
                driver: driver,
                status: trip.status,
              ),
            ),
            AppSpacing.vGapMd,
          ],
          TripRideSummary(
            trip: trip,
            vehicleKey: TripHistoryWidgetKeys.detailsVehicleRow,
            routeKey: TripHistoryWidgetKeys.detailsRouteBox,
          ),
          if (_hasDetails) ...[
            AppSpacing.vGapMd,
            AppSectionCard(
              child: TripExtraDetails(
                trip: trip,
                bookingIdKey: TripHistoryWidgetKeys.detailsBookingIdRow,
                bookedOnKey: TripHistoryWidgetKeys.detailsBookedOnRow,
                hoursKey: TripHistoryWidgetKeys.detailsHoursRow,
                terminalKey: TripHistoryWidgetKeys.detailsTerminalRow,
                flightNumberKey: TripHistoryWidgetKeys.detailsFlightNumberRow,
                meetAndGreetKey: TripHistoryWidgetKeys.detailsMeetAndGreetRow,
                meetAndGreetNameKey:
                    TripHistoryWidgetKeys.detailsMeetAndGreetNameRow,
                boosterSeatKey: TripHistoryWidgetKeys.detailsBoosterSeatRow,
              ),
            ),
          ],
          if (trip.note case final note? when note.isNotEmpty) ...[
            AppSpacing.vGapLg,
            Text(l10n.kNotesTitle, style: text.titleMedium),
            AppSpacing.vGapMd,
            AppSectionCard(
              child: Text(
                note,
                key: TripHistoryWidgetKeys.detailsNotesText,
                style: text.bodyMedium,
              ),
            ),
          ],
          if (trip.hasFareBreakdown) ...[
            AppSpacing.vGapLg,
            Text(l10n.kFareBreakdown, style: text.titleMedium),
            AppSpacing.vGapMd,
            FareBreakdownCard(
              fare: trip,
              currencyCode: trip.currencyCode,
              rowKey: TripHistoryWidgetKeys.detailsFareRow,
              subtotalKey: TripHistoryWidgetKeys.detailsFareSubtotalRow,
              totalKey: TripHistoryWidgetKeys.detailsFareTotalRow,
            ),
          ],
          if (trip.status == TripStatus.cancelled)
            TripCancellationCharges(trip: trip),
          TripPaymentDetails(trip: trip),
          if (trip.userRating case final rating?)
            TripRatingDetails(rating: rating),
          if (trip.status == TripStatus.driverPending) ...[
            AppSpacing.vGapMd,
            AppInfoBanner(
              key: TripHistoryWidgetKeys.detailsPendingBanner,
              title: l10n.kDriverAssignmentPending,
              message: l10n.kDriverAssignmentPendingMessage,
            ),
          ],
          if (trip.status.isLive) ...[
            AppSpacing.vGapLg,
            AppButton.primary(
              key: TripHistoryWidgetKeys.detailsGoToRideButton,
              label: l10n.kGoToRide,
              onPressed: () =>
                  context.push(ActiveRideScreen.routeName, extra: trip),
            ),
          ],
          if (trip.status.canCancel) ...[
            // No gap under Go to Ride: the link's line height already spaces it.
            if (!trip.status.isLive) AppSpacing.vGapLg,
            Center(
              child: AppTextLink(
                key: TripHistoryWidgetKeys.detailsCancelRideButton,
                text: l10n.kCancelRide,
                color: context.colors.error,
                style: AppTextStyles.button,
                onTap: () =>
                    context.push(CancelTripScreen.routeName, extra: trip),
              ),
            ),
          ],
          if (trip.status == TripStatus.completed) ...[
            // TODO(trips): the "Amount paid" line is hidden for now. Restore
            // it with TripHistoryWidgetKeys.detailsAmountPaidText and
            // l10n.kAmountPaid.
            if (trip.canRateDriver) ...[
              AppSpacing.vGapLg,
              AppButton.primary(
                key: TripHistoryWidgetKeys.detailsRateButton,
                label: l10n.kRateDriver,
                onPressed: () =>
                    context.push(RateDriverScreen.routeName, extra: trip),
              ),
            ],
            // TODO(trips): "Book this route again" button is hidden until
            // rebooking is supported. Restore it with
            // TripHistoryWidgetKeys.detailsBookAgainButton and
            // l10n.kBookRouteAgain.
          ],
          AppSpacing.vGapLg,
        ],
      ),
    );
  }
}
