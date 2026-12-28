import 'package:flutter/widgets.dart';

import '../enums/distance_unit.dart';
import '../services/location_service/geo_point.dart';

/// Fixed, non-design values. App name comes from env (`EnvironmentConfig`).
@immutable
abstract final class AppConstants {
  const AppConstants._();

  // Debug login: prefilled on Login in debug, non-production builds only
  // (gated by `EnvironmentConfig.debugEmail`). Empty strings turn it off.
  static const String debugEmail = 'david@yopmail.com';
  static const String debugPassword = 'Qwerty@1234';

  // Pagination
  static const int defaultPageSize = 20;

  /// Chat history page (`limit`; the API's default is 100).
  static const int chatPageSize = 50;

  /// Distance from the bottom (px) at which the next page is requested.
  static const double scrollOffset = 100;

  /// Digits in an SMS code (`/api/otp/verify`).
  static const int otpLength = 4;

  /// Lines an address shows on a trip card before the ellipsis (trip
  /// details and other screens show it in full).
  static const int addressPreviewMaxLines = 2;

  /// Shows the caption chips ("PICKUP", address …) above map markers;
  /// false hides them on every map.
  static const bool showMapLabels = true;

  /// A map the user moved away fits its content again by itself after
  /// `AppMotion.mapAutoRefitDelay`; false leaves that to the refit button.
  static const bool mapAutoRefit = true;

  /// Social login on every platform; false keeps all its buttons on
  /// "Coming soon", whatever is configured.
  static const bool socialLoginEnabled = true;

  // TODO(tips): turn back on when riders may tip drivers again.
  /// Tipping the driver (Rate Driver tip, Retry Tip, the failed-tip banner);
  /// false hides it everywhere. Paid tips still show in the trip's payment.
  static const bool tipsEnabled = false;

  /// Lines the address under a map marker's label may take (1 or 2).
  static const int mapLabelAddressMaxLines = 1;

  /// Sent as `deviceToken` (required at sign-up) when there is no FCM token:
  /// no Firebase config for the flavor, or the token couldn't be fetched.
  static const String placeholderDeviceToken = 'pending-fcm-token';

  /// Domain of Apple "Hide My Email" relay addresses (Sign in with Apple).
  static const String appleRelayEmailDomain = '@privaterelay.appleid.com';

  /// iOS: tries × delay to wait for the APNs token before asking FCM.
  static const int apnsTokenAttempts = 10;
  static const Duration apnsTokenRetryDelay = Duration(milliseconds: 400);

  /// Wait before "Resend code" is enabled, and the countdown tick.
  static const Duration otpResendWait = Duration(seconds: 30);
  static const Duration countdownTick = Duration(seconds: 1);

  /// How long connectivity must stay changed before the offline / online
  /// alert shows, so launch-time flaps (none → wifi) stay silent.
  static const Duration connectivityAlertDelay = Duration(seconds: 2);

  /// Timeout of the TCP reachability check to the API host.
  static const Duration reachabilityTimeout = Duration(seconds: 3);

  /// Wait before re-reading a booking whose tip charge is already running
  /// (409 from the rating endpoints).
  static const Duration tipChargeWait = Duration(seconds: 3);

  /// Highest driver tip (USD) the rider can enter.
  static const int maxTipAmount = 500;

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

  /// Map content spanning less than this (metres) is shown at
  /// [mapStreetZoom] instead of zooming in to fit it.
  static const double mapMinFitMeters = 100;

  /// Where a map opens when the location is unknown (Manhattan).
  static const GeoPoint defaultMapCenter = GeoPoint(40.7580, -73.9855);

  /// Wait after the last keystroke before searching places.
  static const Duration placeSearchDebounce = Duration(milliseconds: 350);

  /// Characters typed before place search starts.
  static const int placeSearchMinLength = 2;

  /// Recent drop-offs kept for Choose Location's suggestions.
  static const int recentDropOffsLimit = 5;

  // Booking
  /// A ride can be scheduled no sooner than this from now.
  static const Duration pickupMinLeadTime = Duration(hours: 2);

  /// A ride can be scheduled no later than this from now.
  static const Duration pickupMaxLeadTime = Duration(days: 60);

  /// Cached hourly settings are refreshed in the background on every
  /// this-many opens of the booking screen (fetched at once when uncached).
  static const int hourlySettingsRefreshEvery = 5;

  /// Default character limit of a text field that sets no `maxLength`
  /// of its own (no counter shown).
  static const int fieldMaxLength = 200;

  /// Longest booking note (`note`, API limit).
  static const int bookingNoteMaxLength = 500;

  /// Longest rating feedback, same as the booking note.
  static const int ratingFeedbackMaxLength = 500;

  /// Longest chat message.
  static const int chatMessageMaxLength = 1000;

  /// Most lines the chat composer grows to before it scrolls.
  static const int chatComposerMaxLines = 3;

  /// Stars on a rating bar (the API takes 0–5).
  static const int ratingMaxStars = 5;

  /// Lines of a multi-line text box (rating remarks, booking notes).
  static const int multilineFieldLines = 3;

  /// Currency of every fare (the API sends amounts without one).
  static const String currencyCode = 'USD';

  /// Decimal places every money amount is rounded to and shown with.
  static const int currencyDecimals = 2;

  /// Unit trip distances are shown in. The API sends miles; switch to
  /// [DistanceUnit.kilometres] to show km instead.
  static const DistanceUnit distanceUnit = DistanceUnit.miles;

  /// `intl` pattern of a trip distance (`1,204.32`, `2.3`).
  static const String distancePattern = '#,##0.##';
}
