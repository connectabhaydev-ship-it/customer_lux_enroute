import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../trip_history/presentation/bloc/trip_details_cubit.dart';
import '../../../trip_history/presentation/bloc/trip_details_state.dart';
import '../../../trip_history/presentation/screens/cancel_trip_screen.dart';
import '../args/booking_confirmation_args.dart';
import 'choose_vehicle_screen.dart';

/// Booking confirmation: black panel with "Your SUV Ride is booked.", the
/// route, pickup time + status and the car; Back to Home and a red Cancel link
/// below. Back to Home (or system back) goes Home: the ride is booked, so returning to
/// Ride Summary would only allow booking it twice. The status updates live
/// when a push about the booking arrives (driver assigned …).
class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({required this.args, super.key});

  final BookingConfirmationArgs args;

  static const String path = 'confirmation';
  static const String routeName = '${ChooseVehicleScreen.routeName}/$path';

  /// Cancel Ride (the shared trip page) for this booking.
  static const String cancelRouteName = '$routeName/${CancelTripScreen.path}';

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
    return BlocProvider(
      create: (_) =>
          getIt<TripDetailsCubit>(param1: args.bookingId)..open(args.toTrip()),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) goHome();
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppSystemUi.light,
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
                      fit: StackFit.expand,
                      children: [
                        // The car is a fixed layer under the content, pinned
                        // to the panel's bottom-end corner; only the content
                        // above it scrolls.
                        // TODO(icon): car image placeholder when the vehicle has none.
                        if (imageUrl != null)
                          PositionedDirectional(
                            end: 0,
                            bottom: 0,
                            width:
                                MediaQuery.sizeOf(context).width *
                                AppSizes.vehicleCardImageWidthFactor,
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
                                        context.pickupDateTime(scheduledAt),
                                        key: BookingWidgetKeys
                                            .confirmationDateTimeText,
                                        style: text.titleMedium?.copyWith(
                                          color: onDark,
                                        ),
                                      ),
                                      AppSpacing.vGapXs,
                                      BlocSelector<
                                        TripDetailsCubit,
                                        TripDetailsState,
                                        TripStatus
                                      >(
                                        // A new booking waits for a driver.
                                        selector: (state) =>
                                            state.trip?.status ??
                                            TripStatus.driverPending,
                                        builder: (_, status) => AppStatusLabel(
                                          key: BookingWidgetKeys
                                              .confirmationStatus,
                                          text: status.label(l10n),
                                          tone: status.tone,
                                          style: text.bodyLarge,
                                        ),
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
                        // TODO(share): Share Ride is hidden for now.
                        AppButton.primary(
                          key: BookingWidgetKeys.confirmationHomeButton,
                          label: l10n.kBackToHome,
                          onPressed: goHome,
                        ),
                        // No gap: the link's line height already spaces it.
                        AppTextLink(
                          key: BookingWidgetKeys.confirmationCancelButton,
                          text: l10n.kCancel,
                          color: colors.error,
                          style: AppTextStyles.button,
                          onTap: () => unawaited(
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
      ),
    );
  }
}
