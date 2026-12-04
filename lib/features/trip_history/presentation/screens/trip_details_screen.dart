import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../booking/presentation/widgets/fare_breakdown_card.dart';
import '../../domain/entities/trip_entity.dart';
import '../widgets/trip_cancellation_charges.dart';
import '../widgets/trip_date_time.dart';
import '../widgets/trip_extra_details.dart';
import '../widgets/trip_payment_details.dart';
import '../widgets/trip_ride_summary.dart';
import '../widgets/trip_route_map.dart';
import '../widgets/trip_section.dart';
import '../widgets/trip_status_label.dart';
import 'cancel_trip_screen.dart';
import 'ride_support_screen.dart';
import 'trip_history_screen.dart';
import 'trip_receipt_screen.dart';

/// Trip details: route map, pickup time and status, vehicle, route, the
/// booking choices, notes, fare breakdown (cancelled: the booked fare,
/// then the fee in its own section), payment card and payment /
/// refund statuses (who cancelled, under the status), and the actions for the trip's [TripStatus] (pending → notice banner, upcoming →
/// "Cancel Ride", completed → amount paid, receipt and "Book this route again").
class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({required this.trip, super.key});

  final TripEntity trip;

  static const String path = 'details';
  static const String routeName = '${TripHistoryScreen.routeName}/$path';

  /// Booking code or any booking choice to list.
  bool get _hasDetails =>
      (trip.ticketId?.isNotEmpty ?? false) || trip.hasExtras;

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
          TripRideSummary(
            trip: trip,
            vehicleKey: TripHistoryWidgetKeys.detailsVehicleRow,
            routeKey: TripHistoryWidgetKeys.detailsRouteBox,
          ),
          if (_hasDetails) ...[
            AppSpacing.vGapMd,
            TripSection(
              child: TripExtraDetails(
                trip: trip,
                bookingIdKey: TripHistoryWidgetKeys.detailsBookingIdRow,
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
            TripSection(
              child: Text(
                note,
                key: TripHistoryWidgetKeys.detailsNotesText,
                style: text.bodyMedium,
              ),
            ),
          ],
          if (trip.rideFare.hasFareBreakdown) ...[
            AppSpacing.vGapLg,
            Text(l10n.kFareBreakdown, style: text.titleMedium),
            AppSpacing.vGapMd,
            FareBreakdownCard(
              fare: trip.rideFare,
              currencyCode: trip.currencyCode,
              rowKey: TripHistoryWidgetKeys.detailsFareRow,
              subtotalKey: TripHistoryWidgetKeys.detailsFareSubtotalRow,
              totalKey: TripHistoryWidgetKeys.detailsFareTotalRow,
            ),
          ],
          if (trip.status == TripStatus.cancelled)
            TripCancellationCharges(trip: trip),
          TripPaymentDetails(trip: trip),
          if (trip.status == TripStatus.driverPending) ...[
            AppSpacing.vGapMd,
            AppInfoBanner(
              key: TripHistoryWidgetKeys.detailsPendingBanner,
              title: l10n.kDriverAssignmentPending,
              message: l10n.kDriverAssignmentPendingMessage,
            ),
          ],
          if (trip.status.canCancel) ...[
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
