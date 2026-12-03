import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../trip_history/presentation/screens/cancel_trip_screen.dart';
import '../args/booking_confirmation_args.dart';
import 'choose_vehicle_screen.dart';

/// Booking confirmation: black panel with "Your SUV Ride is booked.", the
/// route, pickup time + status and the car; Share Ride and Cancel Ride below.
/// Back (button or system) goes Home: the ride is booked, so returning to
/// Ride Summary would only allow booking it twice.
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
      args.draft.dropOff,
      args.draft.scheduledAt,
      args.vehicle.imageUrl,
    );
    void goHome() => context.go(HomeScreen.routeName);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goHome();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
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
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AppCircleButton.back(
                            key: BookingWidgetKeys.confirmationBackButton,
                            onTap: goHome,
                          ),
                        ).withPadding(AppSpacing.screenWithVertical),
                        // The car fills only the space left below the
                        // content, so the back button can't push the card
                        // onto it; on short screens the panel scrolls.
                        Expanded(
                          child: CustomScrollView(
                            slivers: [
                              SliverPadding(
                                padding: AppSpacing.screen,
                                sliver: SliverToBoxAdapter(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        l10n.kRideBooked(args.vehicle.name),
                                        key: BookingWidgetKeys
                                            .confirmationTitleText,
                                        style: text.headlineLarge?.copyWith(
                                          color: onDark,
                                        ),
                                      ),
                                      AppSpacing.vGapXl,
                                      RouteStops(
                                        key:
                                            BookingWidgetKeys.confirmationRoute,
                                        onDark: true,
                                        accentCaptions: true,
                                        divided: true,
                                        stops: [
                                          RouteStop(
                                            caption: l10n.kPickupCaption,
                                            address: args.draft.pickup.label,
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              context.pickupDateTime(
                                                scheduledAt,
                                              ),
                                              key: BookingWidgetKeys
                                                  .confirmationDateTimeText,
                                              style: text.titleMedium?.copyWith(
                                                color: onDark,
                                              ),
                                            ),
                                            AppSpacing.vGapXs,
                                            AppStatusLabel(
                                              key: BookingWidgetKeys
                                                  .confirmationStatus,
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
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Align(
                                  alignment: AlignmentDirectional.bottomEnd,
                                  // TODO(icon): car image placeholder when the vehicle has none.
                                  child: imageUrl == null
                                      ? null
                                      : UniversalImage.network(
                                          imageUrl,
                                          fit: BoxFit.contain,
                                        ).withPadding(
                                          const EdgeInsetsDirectional.only(
                                            start: AppSpacing.xl,
                                            top: AppSpacing.xl,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                        onPressed: () =>
                            alertService.showAlert(l10n.kComingSoon),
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
      ),
    );
  }
}
