import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../trip_history/presentation/bloc/trip_details_cubit.dart';
import '../../../trip_history/presentation/bloc/trip_details_state.dart';
import '../../../trip_history/presentation/screens/cancel_trip_screen.dart';
import '../args/booking_confirmation_args.dart';
import 'choose_vehicle_screen.dart';

/// Booking confirmation: back button, "Your SUV Ride is booked." and a gray
/// card with the car, pickup time, status below it and the fare at the
/// end, and the route; Back to Home and a
/// red Cancel link below. Back (button or system) goes Home: the ride is
/// booked, so returning to Ride Summary would only allow booking it twice. The
/// status updates live when a push about the booking arrives (driver
/// assigned …).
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
    final (dropOff, scheduledAt, imageUrl, fare) = (
      args.draft.dropOff,
      args.draft.scheduledAt,
      args.vehicle.imageUrl,
      args.vehicle.fare,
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
        child: Scaffold(
          key: BookingWidgetKeys.confirmationPage,
          appBar: AppAppBar(showBack: true, onBack: goHome),
          // Buttons scroll with the content (not pinned); the content ends
          // with the system inset so it scrolls behind the gesture bar.
          body: SingleChildScrollView(
            padding: AppSpacing.screen.copyWith(
              bottom: AppSpacing.md + context.bottomInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.kRideBooked(args.vehicle.name),
                  key: BookingWidgetKeys.confirmationTitleText,
                  style: text.displaySmall,
                ),
                AppSpacing.vGapLg,
                Container(
                  padding: AppSpacing.card,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: AppRadius.tripCard,
                    border: Border.all(
                      color: colors.outlineVariant,
                      width: AppSizes.borderThin,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: AppRadius.card,
                        child: ColoredBox(
                          color: colors.surface,
                          child: AspectRatio(
                            aspectRatio: AppSizes.confirmationCarAspectRatio,
                            child: VehicleImage(imageUrl),
                          ),
                        ),
                      ),
                      AppSpacing.vGapMd,
                      // Date with the status below it; the booked fare
                      // is pinned to the end, scaling down instead of wrapping.
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.pickupDateTime(scheduledAt),
                                  key: BookingWidgetKeys
                                      .confirmationDateTimeText,
                                  style: text.titleMedium,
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
                                    key: BookingWidgetKeys.confirmationStatus,
                                    text: status.label(l10n),
                                    tone: status.tone,
                                    style: text.bodyLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (fare != null) ...[
                            AppSpacing.hGapSm,
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  CurrencyUtils.format(
                                    fare,
                                    currencyCode: args.vehicle.currencyCode,
                                  ),
                                  key: BookingWidgetKeys.confirmationAmountText,
                                  style: text.headlineSmall,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      AppSpacing.vGapMd,
                      RouteCard(
                        key: BookingWidgetKeys.confirmationRoute,
                        onCard: true,
                        pickup: args.draft.pickup.label,
                        dropOff: dropOff?.label,
                      ),
                    ],
                  ),
                ),
                AppSpacing.vGapXxl,
                // TODO(share): Share Ride is hidden for now.
                AppButton.primary(
                  key: BookingWidgetKeys.confirmationHomeButton,
                  label: l10n.kBackToHome,
                  onPressed: goHome,
                ),
                // No gap: the link's line height already spaces it.
                // Centred: the column stretches its children.
                Center(
                  child: AppTextLink(
                    key: BookingWidgetKeys.confirmationCancelButton,
                    text: l10n.kCancelRide,
                    color: colors.error,
                    style: AppTextStyles.button,
                    onTap: () => unawaited(
                      context.push<void>(
                        BookingConfirmationScreen.cancelRouteName,
                        extra: args.toTrip(),
                      ),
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
