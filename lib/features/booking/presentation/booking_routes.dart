import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../../core/services/navigation_service/router.dart';
import '../../../injection_container.dart';
import '../../trip_history/domain/entities/trip_entity.dart';
import '../../trip_history/presentation/screens/cancel_trip_screen.dart';
import 'args/booking_confirmation_args.dart';
import 'args/booking_request_args.dart';
import 'args/choose_location_args.dart';
import 'args/choose_vehicle_args.dart';
import 'args/pickup_date_time_args.dart';
import 'args/ride_summary_args.dart';
import 'screens/booking_confirmation_screen.dart';
import 'screens/booking_request_screen.dart';
import 'screens/choose_location_screen.dart';
import 'screens/choose_on_map_screen.dart';
import 'screens/choose_vehicle_screen.dart';
import 'screens/pickup_date_time_screen.dart';
import 'screens/ride_summary_screen.dart';

/// Booking flow. Opens on the root navigator, above the bottom nav.
@immutable
abstract final class BookingRoutes {
  const BookingRoutes._();

  static final List<RouteBase> routes = [
    appRoute(
      path: BookingRequestScreen.routeName,
      parentNavigatorKey: navigationService.navigatorStateKey,
      // Extra is optional: Home's recent destinations pass a drop-off.
      builder: (_, state) => BookingRequestScreen(
        args: state.extra is BookingRequestArgs
            ? state.extra! as BookingRequestArgs
            : const BookingRequestArgs(),
      ),
      routes: [
        appRoute(
          path: ChooseLocationScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: requireExtra<ChooseLocationArgs>(
            BookingRequestScreen.routeName,
          ),
          builder: (_, state) =>
              ChooseLocationScreen(args: state.extra! as ChooseLocationArgs),
          routes: [
            appRoute(
              path: ChooseOnMapScreen.path,
              parentNavigatorKey: navigationService.navigatorStateKey,
              redirect: requireExtra<ChooseOnMapArgs>(
                BookingRequestScreen.routeName,
              ),
              builder: (_, state) =>
                  ChooseOnMapScreen(args: state.extra! as ChooseOnMapArgs),
            ),
          ],
        ),
        appRoute(
          path: PickupDateTimeScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: requireExtra<PickupDateTimeArgs>(
            BookingRequestScreen.routeName,
          ),
          builder: (_, state) =>
              PickupDateTimeScreen(args: state.extra! as PickupDateTimeArgs),
        ),
        appRoute(
          path: ChooseVehicleScreen.path,
          parentNavigatorKey: navigationService.navigatorStateKey,
          redirect: requireExtra<ChooseVehicleArgs>(
            BookingRequestScreen.routeName,
          ),
          builder: (_, state) =>
              ChooseVehicleScreen(args: state.extra! as ChooseVehicleArgs),
          routes: [
            appRoute(
              path: RideSummaryScreen.path,
              parentNavigatorKey: navigationService.navigatorStateKey,
              redirect: requireExtra<RideSummaryArgs>(
                BookingRequestScreen.routeName,
              ),
              builder: (_, state) =>
                  RideSummaryScreen(args: state.extra! as RideSummaryArgs),
            ),
            appRoute(
              path: BookingConfirmationScreen.path,
              parentNavigatorKey: navigationService.navigatorStateKey,
              redirect: requireExtra<BookingConfirmationArgs>(
                BookingRequestScreen.routeName,
              ),
              builder: (_, state) => BookingConfirmationScreen(
                args: state.extra! as BookingConfirmationArgs,
              ),
              routes: [
                appRoute(
                  path: CancelTripScreen.path,
                  parentNavigatorKey: navigationService.navigatorStateKey,
                  redirect: requireExtra<TripEntity>(
                    BookingRequestScreen.routeName,
                  ),
                  builder: (_, state) =>
                      CancelTripScreen(trip: state.extra! as TripEntity),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}
