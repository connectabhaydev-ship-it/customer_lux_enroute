import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../trip_history/presentation/screens/cancel_trip_screen.dart';
import '../args/booking_confirmation_args.dart';
import 'choose_vehicle_screen.dart';

/// Booking confirmation: black panel with "Your SUV Ride is booked.", the
/// route, pickup time + status and the car; Share Ride and Cancel Ride below.
// TODO(booking): decide where back goes once the booking API exists (Home?).
class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({required this.args, super.key});

  final BookingConfirmationArgs args;

  static const String path = 'confirmation';
  static const String routeName = '${ChooseVehicleScreen.routeName}/$path';

  /// Cancel Ride (the shared trip page) for this booking.
  static const String cancelRouteName = '$routeName/${CancelTripScreen.path}';

  /// A new booking waits for a driver.
  static const TripStatus _status = TripStatus.driverPending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = context.text;
    final onDark = colors.onInverseSurface;
    final (dropOff, scheduledAt, imageUrl) = (
      args.dropOff,
      args.scheduledAt,
      args.vehicle.imageUrl,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: BookingWidgetKeys.confirmationPage,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.inverseSurface,
                  borderRadius: AppRadius.panelBottom,
                ),
                child: Stack(
                  children: [
                    // TODO(icon): car image placeholder when the vehicle has none.
                    if (imageUrl != null)
                      PositionedDirectional(
                        start: AppSpacing.xl,
                        end: AppSpacing.none,
                        bottom: AppSpacing.none,
                        child: UniversalImage.network(
                          imageUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    SafeArea(
                      bottom: false,
                      child: SingleChildScrollView(
                        padding: AppSpacing.screenWithVertical,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppSpacing.vGapXl,
                            Text(
                              l10n.kRideBooked(args.vehicle.name),
                              key: BookingWidgetKeys.confirmationTitleText,
                              style: text.headlineLarge?.copyWith(
                                color: onDark,
                              ),
                            ),
                            AppSpacing.vGapXl,
                            RouteStops(
                              key: BookingWidgetKeys.confirmationRoute,
                              onDark: true,
                              accentCaptions: true,
                              divided: true,
                              stops: [
                                RouteStop(
                                  caption: l10n.kPickupCaption,
                                  address: args.pickup.label,
                                ),
                                if (dropOff != null)
                                  RouteStop(
                                    caption: l10n.kDropOffCaption,
                                    address: dropOff.label,
                                  ),
                              ],
                            ),
                            AppSpacing.vGapXxl,
                            Container(
                              padding: AppSpacing.card,
                              decoration: BoxDecoration(
                                color: onDark.withValues(
                                  alpha: AppOpacity.dragged,
                                ),
                                borderRadius: AppRadius.tripCard,
                                border: Border.all(
                                  color: onDark.withValues(
                                    alpha: AppOpacity.disabledContent,
                                  ),
                                  width: AppSizes.borderThin,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (scheduledAt != null) ...[
                                    Text(
                                      context.pickupDateTime(scheduledAt),
                                      key: BookingWidgetKeys
                                          .confirmationDateTimeText,
                                      style: text.titleMedium?.copyWith(
                                        color: onDark,
                                      ),
                                    ),
                                    AppSpacing.vGapXs,
                                  ],
                                  AppStatusLabel(
                                    key: BookingWidgetKeys.confirmationStatus,
                                    text: _status.label(l10n),
                                    tone: _status.tone,
                                    style: text.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: AppSpacing.screenWithVertical,
                child: Column(
                  children: [
                    AppButton.primary(
                      key: BookingWidgetKeys.confirmationShareButton,
                      label: l10n.kShareRide,
                      // TODO(booking): share the ride details.
                      onPressed: () {},
                    ),
                    AppSpacing.vGapMd,
                    AppButton.destructive(
                      key: BookingWidgetKeys.confirmationCancelButton,
                      label: l10n.kCancelRide,
                      onPressed: () => unawaited(
                        context.push<void>(
                          BookingConfirmationScreen.cancelRouteName,
                          extra: args.toTrip(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
