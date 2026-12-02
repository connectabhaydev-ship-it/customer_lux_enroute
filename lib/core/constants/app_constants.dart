import 'package:flutter/widgets.dart';

import '../services/location_service/geo_point.dart';

/// Fixed, non-design values. App name comes from env (`EnvironmentConfig`).
@immutable
abstract final class AppConstants {
  const AppConstants._();

  // Pagination
  static const int defaultPage = 1;
  static const int defaultPageSize = 20;

  /// Distance from the bottom (px) at which the next page is requested.
  static const double scrollOffset = 100;

  static const ScrollPhysics defaultScrollPhysics = BouncingScrollPhysics();

  /// Digits in an SMS code (`/api/otp/verify`).
  static const int otpLength = 4;

  /// Sent as `deviceToken` until push notifications give a real FCM token.
  // TODO(auth): replace with the FCM token once push notifications are set up.
  static const String placeholderDeviceToken = 'pending-fcm-token';

  /// Wait before "Resend code" is enabled, and the countdown tick.
  static const Duration otpResendWait = Duration(seconds: 30);
  static const Duration countdownTick = Duration(seconds: 1);

  // Payment cards
  /// Digit groups of a card number (`1234-5678-9012-3456`) and an expiry
  /// (`MM-YYYY`).
  static const List<int> cardNumberGroups = [4, 4, 4, 4];
  static const List<int> cardExpiryGroups = [2, 4];
  static const int cvvMinLength = 3;
  static const int cvvMaxLength = 4;

  /// Skeleton rows shown while a list (saved cards …) first loads.
  static const int skeletonItemCount = 2;

  // Phone
  /// ISO code of the country the phone field starts on (see
  /// `CountryPhones.defaultCountry`).
  static const String defaultCountryIso = 'US';

  // Maps
  /// Camera zoom for a single place (street level).
  static const double mapStreetZoom = 16;

  /// Where a map opens when the location is unknown (Manhattan).
  static const GeoPoint defaultMapCenter = GeoPoint(40.7580, -73.9855);

  /// Wait after the last keystroke before searching places.
  static const Duration placeSearchDebounce = Duration(milliseconds: 350);

  /// Characters typed before place search starts.
  static const int placeSearchMinLength = 2;

  // Booking
  /// Gap between pickup time slots (10:30 am · 11:00 am …).
  static const Duration pickupSlotInterval = Duration(minutes: 30);
}
