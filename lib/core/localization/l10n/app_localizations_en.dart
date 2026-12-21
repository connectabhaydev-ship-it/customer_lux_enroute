// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get kSomethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get kYouAreOffline => 'You are offline';

  @override
  String get kYouAreOnline => 'You are back online';

  @override
  String get kSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get kSessionEndedTitle => 'You\'ve Been Logged Out';

  @override
  String get kSessionEndedMessage =>
      'Your session has ended. This can happen if your account was used on another device. Please log in again to continue.';

  @override
  String get kLogInAgain => 'Log In Again';

  @override
  String get kCancel => 'Cancel';

  @override
  String get kPleaseWait => 'Please wait';

  @override
  String get kOpenSettings => 'Open Settings';

  @override
  String get kUploadPhoto => 'Upload Photo';

  @override
  String get kTakePhoto => 'Take Photo';

  @override
  String get kChooseFromGallery => 'Choose from Gallery';

  @override
  String get kCropImage => 'Crop Image';

  @override
  String get kTurnOnCameraAccess => 'Turn On Camera Access';

  @override
  String get kTurnOnPhotoAccess => 'Turn On Photo Access';

  @override
  String get kCameraPermissionDescription =>
      'The camera is off for LUX Enroute. Turn it on in Settings to take your photo.';

  @override
  String get kPhotosPermissionDescription =>
      'Photo access is off for LUX Enroute. Turn it on in Settings to choose your photo.';

  @override
  String get kErrorTimeout =>
      'The connection timed out. Please check your internet connection.';

  @override
  String get kErrorNoInternet => 'No internet connection.';

  @override
  String get kErrorBadCertificate => 'The connection is not secure.';

  @override
  String get kErrorDataFormat => 'Received data in an unexpected format.';

  @override
  String kErrorServer(int statusCode) {
    return 'The server is not responding ($statusCode). Please try again in a moment.';
  }

  @override
  String kErrorBadResponse(int statusCode) {
    return 'Received an invalid response from the server ($statusCode).';
  }

  @override
  String get kEmailRequired => 'Email is required';

  @override
  String get kInvalidEmail => 'Please enter a valid email address';

  @override
  String get kPasswordRequired => 'Password is required';

  @override
  String get kInvalidPassword =>
      'Password must be at least 8 characters, include an uppercase letter, a number, and a special character';

  @override
  String get kConfirmPasswordRequired => 'Please confirm your password';

  @override
  String get kPasswordDoNotMatch => 'Passwords do not match';

  @override
  String get kNewPasswordRequired => 'New password is required';

  @override
  String get kInvalidNewPassword =>
      'New password must be at least 8 characters, include an uppercase letter, a number, and a special character';

  @override
  String get kOldNewCannotBeSame =>
      'New password cannot be the same as the old password';

  @override
  String get kNameRequired => 'Name is required';

  @override
  String get kInvalidName => 'Please enter a valid name';

  @override
  String get kMobileNumberRequired => 'Phone number is required';

  @override
  String kInvalidMobileForCountry(String country) {
    return 'Enter a valid $country phone number';
  }

  @override
  String get kSelectCountry => 'Select country';

  @override
  String get kSearchCountry => 'Search country or code';

  @override
  String get kOtpRequired => 'OTP is required';

  @override
  String kOtpWrongLength(int length) {
    return 'OTP must be $length digits long';
  }

  @override
  String get kOtpDigitsOnly => 'OTP must contain digits only';

  @override
  String get kEmailAddress => 'Email address';

  @override
  String get kEnterYourEmail => 'Enter your email address';

  @override
  String get kPassword => 'Password';

  @override
  String get kEnterYourPassword => 'Password';

  @override
  String get kShowPassword => 'Show password';

  @override
  String get kHidePassword => 'Hide password';

  @override
  String get kConfirmPassword => 'Confirm password';

  @override
  String get kEnterConfirmPassword => 'Confirm password';

  @override
  String get kVerificationCode => 'Verification code';

  @override
  String get kPhoneNumber => 'Phone number';

  @override
  String get kEnterYourPhone => 'Enter your phone number';

  @override
  String get kResendCodeIn => 'Resend code in';

  @override
  String get kResendCode => 'Resend code';

  @override
  String get kEditPhoto => 'Edit photo';

  @override
  String get kWelcomeTitleStart => 'Your trip,';

  @override
  String get kWelcomeTitleAccent => 'planned ahead';

  @override
  String get kWelcomeSubtitle =>
      'Schedule your pickup at least 2 hours in advance.';

  @override
  String get kContinueWithEmail => 'Continue with email';

  @override
  String get kContinueWithApple => 'Continue with Apple';

  @override
  String get kContinueWithGoogle => 'Continue with Google';

  @override
  String get kOr => 'OR';

  @override
  String get kOrContinueWith => 'or continue with';

  @override
  String get kApple => 'Apple';

  @override
  String get kGoogle => 'Google';

  @override
  String get kComingSoon => 'Coming soon';

  @override
  String get kNoAccount => 'Don\'t have an account?';

  @override
  String get kSignUp => 'Sign Up';

  @override
  String get kHaveAccount => 'Already have an account?';

  @override
  String get kLogIn => 'Log in';

  @override
  String get kSocialSignInUnavailable =>
      'This sign-in option isn\'t available yet.';

  @override
  String get kSocialSignInFailed => 'Couldn\'t sign in. Please try again.';

  @override
  String get kAddPhoneNumber => 'Add your phone number';

  @override
  String get kAddPhoneNumberSubtitle =>
      'We\'ll send a verification code to finish creating your account.';

  @override
  String get kCouldNotOpenLink => 'Couldn\'t open the link';

  @override
  String get kWelcomeBack => 'Welcome back';

  @override
  String get kSignInSubtitle => 'Sign in to plan your next trip.';

  @override
  String get kForgotPassword => 'Forgot password?';

  @override
  String get kLogin => 'Login';

  @override
  String get kTermsAndConditions => 'Terms and Conditions';

  @override
  String get kPrivacyPolicy => 'Privacy Policy';

  @override
  String get kCopyright => 'Copyright';

  @override
  String get kHelp => 'Help';

  @override
  String get kRefundPolicy => 'Refund Policy';

  @override
  String get kDisclaimer => 'Disclaimer';

  @override
  String get kPageLoadFailed => 'Couldn\'t load this page';

  @override
  String get kPageNotFound => 'Page not found';

  @override
  String get kPageNotFoundMessage =>
      'This page doesn\'t exist or is no longer available.';

  @override
  String get kGoBack => 'Go Back';

  @override
  String get kCreateYourAccount => 'Create your account';

  @override
  String get kCreateAccountSubtitle =>
      'A few details, then you\'re ready to go.';

  @override
  String get kFullName => 'Full name';

  @override
  String get kEnterFullName => 'Enter your full name';

  @override
  String get kAgreeToTermsPrefix => 'I agree to the ';

  @override
  String get kAgreeToTermsJoin => ' and ';

  @override
  String get kAgreeToTermsSuffix => '.';

  @override
  String get kAcceptTermsRequired =>
      'Please accept the Terms and Conditions and Privacy Policy.';

  @override
  String get kCreateAccount => 'Create Account';

  @override
  String get kVerifyYourEmail => 'Verify your email';

  @override
  String get kVerifyYourPhone => 'Verify your phone';

  @override
  String kEnterCodeSentTo(int length, String destination) {
    return 'Enter the $length-digit code sent to $destination';
  }

  @override
  String get kVerify => 'Verify';

  @override
  String get kChangeEmail => 'Change email';

  @override
  String get kChangePhoneNumber => 'Change phone number';

  @override
  String get kForgotPasswordSubtitle =>
      'Enter your account phone number and we\'ll send you a verification code.';

  @override
  String get kSendVerificationCode => 'Send Verification Code';

  @override
  String get kSetNewPassword => 'Set a new password';

  @override
  String get kSetNewPasswordSubtitle =>
      'Choose a password you haven\'t used before.';

  @override
  String get kResetPassword => 'Reset Password';

  @override
  String get kResetPasswordFootnote =>
      'After resetting, sign in with your new password.';

  @override
  String get kPasswordResetDone =>
      'Your password has been reset. Please sign in.';

  @override
  String get kPasswordChanged => 'Your password has been changed.';

  @override
  String get kHome => 'Home';

  @override
  String get kTripHistory => 'Trip History';

  @override
  String get kUpcoming => 'Upcoming';

  @override
  String get kPast => 'Past';

  @override
  String get kNoUpcomingRides => 'No upcoming trips';

  @override
  String get kNoUpcomingRidesMessage =>
      'Plan your next trip at least 2 hours ahead. Your scheduled trips will appear here.';

  @override
  String get kNoPastRides => 'No past trips';

  @override
  String get kNoPastRidesMessage => 'Your completed trips will appear here.';

  @override
  String get kPickupCaption => 'PICKUP';

  @override
  String get kDropOffCaption => 'DROP-OFF';

  @override
  String get kViewTripDetails => 'View trip details';

  @override
  String get kDriverPending => 'Driver pending';

  @override
  String get kDriverAssigned => 'Driver assigned';

  @override
  String get kDriverEnRoute => 'Driver on the way';

  @override
  String get kDriverArrived => 'Driver arrived';

  @override
  String get kTripOnTrip => 'On trip';

  @override
  String get kTripCompleted => 'Completed';

  @override
  String get kTripCancelled => 'Cancelled';

  @override
  String get kTripDetails => 'Trip Details';

  @override
  String get kBookingId => 'Booking ID';

  @override
  String get kBookingIdLabel => 'Booking ID: ';

  @override
  String get kBookedOnLabel => 'Booked On: ';

  @override
  String get kNoteLabel => 'Note:';

  @override
  String get kAirportDetails => 'Airport Details';

  @override
  String get kCancelRide => 'Cancel Trip';

  @override
  String get kCancelRideMessage => 'Are you sure you want to cancel this trip?';

  @override
  String get kYesCancel => 'Yes, Cancel';

  @override
  String get kCancelRideTitle => 'Cancel this scheduled trip?';

  @override
  String get kCancelRideSubtitle =>
      'Review any cancellation fee before confirming.';

  @override
  String get kKeepMyRide => 'Keep my trip';

  @override
  String get kConfirmCancellation => 'Confirm Cancellation';

  @override
  String get kCancelledRide => 'Cancelled Trip';

  @override
  String get kRideWasCancelled => 'This trip was cancelled';

  @override
  String get kNoCancellationCharge => 'No cancellation charge';

  @override
  String get kBackToHome => 'Back to Home';

  @override
  String get kBackToWelcome => 'Back to Welcome';

  @override
  String get kBackToPastRides => 'Back to past trips';

  @override
  String get kViewReceipt => 'View Receipt';

  @override
  String get kAmountPaid => 'Amount paid';

  @override
  String get kTripCaption => 'TRIP';

  @override
  String get kRideFare => 'Trip fare';

  @override
  String get kTotalPaid => 'Total paid';

  @override
  String get kReceiptHelp =>
      'Need help with this charge? Contact support from your trip details.';

  @override
  String get kBookRouteAgain => 'Book this route again';

  @override
  String get kDriverAssignmentPending => 'Driver assignment pending';

  @override
  String get kDriverAssignmentPendingMessage =>
      'Your request is received. We will notify you when a driver is assigned.';

  @override
  String get kGetHelpWithRide => 'Get help with this trip';

  @override
  String get kRideSupport => 'Trip Support';

  @override
  String get kHowCanWeHelp => 'How can we help?';

  @override
  String get kSupportPickupOrDriver => 'Pickup or driver issue';

  @override
  String get kSupportPickupOrDriverHint => 'Get help with your scheduled trip.';

  @override
  String get kSupportFarePayment => 'Fare, payment or cancellation';

  @override
  String get kSupportFarePaymentHint =>
      'Include the booking reference with your support request.';

  @override
  String get kBackToTripDetails => 'Back to trip details';

  @override
  String get kMoreOptions => 'More options';

  @override
  String kTripDurationDistance(int minutes, String distance, String unit) {
    return '$minutes min - $distance $unit';
  }

  @override
  String get kDistanceUnitMiles => 'mi';

  @override
  String get kDistanceUnitKilometres => 'Km';

  @override
  String kTripDateTimeHours(String dateTime, String hours) {
    return '$dateTime · $hours';
  }

  @override
  String kTripDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String get kProfile => 'Profile';

  @override
  String get kLogout => 'Logout';

  @override
  String get kPersonalDetails => 'Personal Details';

  @override
  String get kEdit => 'Edit';

  @override
  String get kEditProfile => 'Edit Profile';

  @override
  String get kSaveChanges => 'Save Changes';

  @override
  String get kProfileUpdated => 'Your profile has been updated.';

  @override
  String get kProfilePhotoUpdated => 'Your profile photo has been updated.';

  @override
  String get kCardNumber => 'Card Number';

  @override
  String get kCardNumberHint => 'xxxx-xxxx-xxxx-xxxx';

  @override
  String get kCardHolderName => 'Card Holder Name';

  @override
  String get kEnterCardHolderName => 'Enter Card Holder Name';

  @override
  String get kExpiryDate => 'Expiry Date';

  @override
  String get kExpiryDateHint => 'MM-YYYY';

  @override
  String get kCvv => 'CVV';

  @override
  String get kCvvHint => 'xxx';

  @override
  String get kCardNumberRequired => 'Card number is required';

  @override
  String get kInvalidCardNumber => 'Please enter a valid card number';

  @override
  String get kCardHolderNameRequired => 'Card holder name is required';

  @override
  String get kInvalidCardHolderName => 'Please enter a valid card holder name';

  @override
  String get kExpiryDateRequired => 'Expiry date is required';

  @override
  String get kInvalidExpiryDate => 'Please enter the expiry date as MM-YYYY';

  @override
  String get kCardExpired => 'This card has expired';

  @override
  String get kCvvRequired => 'CVV is required';

  @override
  String get kInvalidCvv => 'Please enter a valid CVV';

  @override
  String get kChangePassword => 'Change Password';

  @override
  String get kCurrentPassword => 'Current Password';

  @override
  String get kNewPassword => 'New Password';

  @override
  String get kConfirmNewPassword => 'Confirm New Password';

  @override
  String get kPayment => 'Payment';

  @override
  String get kAddCard => 'Add card';

  @override
  String get kNoSavedCards => 'No Saved Cards';

  @override
  String get kNoSavedCardsMessage => 'Add a card to pay for your trips faster';

  @override
  String get kAddYourCard => 'Add your card';

  @override
  String get kCardSchemeVisa => 'Visa';

  @override
  String get kCardSchemeMastercard => 'Mastercard';

  @override
  String get kCardSchemeAmex => 'American Express';

  @override
  String get kCardSchemeDiscover => 'Discover';

  @override
  String get kCardSchemeDinersClub => 'Diners Club';

  @override
  String get kCardSchemeJcb => 'JCB';

  @override
  String get kCardSchemeUnionPay => 'UnionPay';

  @override
  String get kCardSchemeCartesBancaires => 'Cartes Bancaires';

  @override
  String get kCardSchemeEftposAu => 'eftpos Australia';

  @override
  String get kCardSchemeInterac => 'Interac';

  @override
  String get kCardSchemeOther => 'Card';

  @override
  String get kCardAdded => 'Card added';

  @override
  String kCardExpiry(String date) {
    return 'Exp $date';
  }

  @override
  String get kCardRemoved => 'Card removed';

  @override
  String get kRemove => 'Remove';

  @override
  String get kRemoveCard => 'Remove card';

  @override
  String get kRemoveCardTitle => 'Remove Card?';

  @override
  String get kRemoveCardMessage => 'Are you sure you want to remove this card?';

  @override
  String get kDefaultCard => 'Default';

  @override
  String get kSetAsDefault => 'Set as default';

  @override
  String get kDefaultCardSet => 'Default card updated';

  @override
  String get kCardFundingCredit => 'Credit';

  @override
  String get kCardFundingDebit => 'Debit';

  @override
  String get kDeleteAccount => 'Delete Account';

  @override
  String get kDeleteAccountTitle => 'Delete Account?';

  @override
  String get kDeleteAccountMessage =>
      'Are you sure you want to delete your account?';

  @override
  String get kAccountDeleted => 'Your account has been deleted.';

  @override
  String get kLogoutTitle => 'Leaving Already?';

  @override
  String get kLogoutMessage =>
      'Are you sure you want to log out of your account?';

  @override
  String get kGoodMorning => 'Good Morning';

  @override
  String get kGoodAfternoon => 'Good Afternoon';

  @override
  String get kGoodEvening => 'Good Evening';

  @override
  String kGreetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get kNotifications => 'Notifications';

  @override
  String get kWhereTo => 'Where to?';

  @override
  String get kBookByTheHour => 'Book by the hour';

  @override
  String get kEnterDropOffLocation => 'Enter Drop-off Location';

  @override
  String get kDropOffHintAirport => 'Heading to the airport?';

  @override
  String get kDropOffHintHotel => 'Back to your hotel?';

  @override
  String get kDropOffHintMeeting => 'Off to a meeting?';

  @override
  String get kDropOffHintDinner => 'Dinner tonight?';

  @override
  String get kPickupDropOff => 'Pickup / Drop-off';

  @override
  String get kOptionForHourly => 'Option for Hourly';

  @override
  String get kEnterPickupLocation => 'Enter Pickup Location';

  @override
  String get kSelectHours => 'Select Hours';

  @override
  String get kSelectDateTime => 'Select Date & Time';

  @override
  String get kIncludingKidsBoosterSeat => 'Including Kids booster seat';

  @override
  String get kIsAirportPickupLocation => 'Is it Airport Pickup Location';

  @override
  String get kEnterTerminalNumber => 'Enter Terminal Number';

  @override
  String get kEnterFlightNumber => 'Enter Flight Number';

  @override
  String get kMeetAndGreetService => 'Meet & Greet Service';

  @override
  String get kTerminalNumber => 'Terminal Number';

  @override
  String get kFlightNumber => 'Flight Number';

  @override
  String get kContinue => 'Continue';

  @override
  String get kChooseLocations => 'Choose Locations';

  @override
  String get kChooseRide => 'Choose Vehicle';

  @override
  String get kEstimatedFare => '(Estimated Fare)';

  @override
  String get kEstimatingFare => 'Estimating fare…';

  @override
  String get kFareUnavailable =>
      'We couldn\'t get a price for this trip. We\'re trying again. Please wait a moment or choose another vehicle.';

  @override
  String get kFareBreakdown => 'Fare Breakdown';

  @override
  String get kCancellationChargesTitle => 'Cancellation Charges';

  @override
  String get kTotal => 'Total';

  @override
  String get kSubtotal => 'Subtotal';

  @override
  String get kBaseFare => 'Base fare';

  @override
  String get kDistanceFare => 'Distance fare';

  @override
  String get kMinimumFare => 'Minimum fare';

  @override
  String get kHourlyFare => 'Hourly fare';

  @override
  String get kAirportFee => 'Airport fee';

  @override
  String get kWaitingCharges => 'Waiting charges';

  @override
  String get kCouponDiscount => 'Coupon discount';

  @override
  String get kReferralDiscount => 'Referral discount';

  @override
  String get kCancellationCharges => 'Cancellation charges';

  @override
  String kRideBooked(String vehicle) {
    return 'Your $vehicle Ride is booked.';
  }

  @override
  String get kPickupDate => 'Pickup date';

  @override
  String get kBookACar => 'Book a Car';

  @override
  String get kScheduleYourRideNow => 'Schedule your trip now';

  @override
  String get kPickupLabel => 'Pickup:';

  @override
  String kDateAtTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get kSchedule => 'Schedule';

  @override
  String get kPreviousMonth => 'Previous month';

  @override
  String get kNextMonth => 'Next month';

  @override
  String get kCurrentLocation => 'Current Location';

  @override
  String get kFetchingLocation => 'Fetching location…';

  @override
  String get kWhereAreYouGoing => 'Where are you going?';

  @override
  String get kRecentDestinations => 'Recent Destinations';

  @override
  String get kRemoveAddressTitle => 'Remove Address?';

  @override
  String get kRemoveAddressMessage =>
      'Are you sure you want to remove this address from your recent destinations?';

  @override
  String get kAddressRemoved => 'Address removed';

  @override
  String get kSelectOnMap => 'Select on map';

  @override
  String get kSelectYourLocation => 'Select your location';

  @override
  String get kChange => 'Change';

  @override
  String get kNewEmailAddress => 'New email address';

  @override
  String get kChangeEmailHint =>
      'We\'ll send a code to your new email to verify it.';

  @override
  String get kChangePhoneHint =>
      'We\'ll send a code to your new phone number to verify it.';

  @override
  String get kSendCode => 'Send Code';

  @override
  String get kNewUpdateAvailable => 'New Update Available';

  @override
  String get kNewUpdateAvailableMessage =>
      'A new version of LUX Enroute is here! Update now for improved performance, new features, and a smoother trip experience.';

  @override
  String get kUpdateNow => 'Update Now';

  @override
  String get kUpdateLater => 'Update Later';

  @override
  String get kEditNumber => 'Edit number';

  @override
  String get kEditEmail => 'Edit email';

  @override
  String get kSelectPickup => 'Select Pickup';

  @override
  String get kSelectDrop => 'Select Drop';

  @override
  String get kAddressNotFound => 'No address here. Move the pin a little.';

  @override
  String get kMyLocation => 'My location';

  @override
  String get kRecenterMap => 'Re-center map';

  @override
  String get kOpenInGoogleMaps => 'Open in Google Maps';

  @override
  String get kLocationPermissionMessage =>
      'Location is off, so we can\'t set your pickup to where you are. Turn it on in Settings to use your current location.';

  @override
  String get kTurnOnLocation => 'Turn On Location';

  @override
  String get kLocationRationaleMessage =>
      'Set your pickup to where you are in one tap, without typing the address.';

  @override
  String get kTurnOnNotifications => 'Turn On Notifications';

  @override
  String get kNotificationRationaleMessage =>
      'Know when your chauffeur accepts, is on the way and has arrived, and never miss a message, even when the app is closed.';

  @override
  String get kNotificationPermissionMessage =>
      'Notifications are off, so you could miss ride updates and chauffeur messages. Turn them on in Settings to stay informed.';

  @override
  String get kNotificationChannelBookings => 'Trip updates';

  @override
  String get kNotificationChannelBookingsDescription =>
      'Driver assigned, arrival and trip status updates.';

  @override
  String get kNotificationChannelGeneral => 'General';

  @override
  String get kNotificationChannelGeneralDescription =>
      'Account updates, offers and announcements.';

  @override
  String kHoursOption(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String kHourlyRideHours(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hourly · $countString hours',
      one: 'Hourly · 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get kHourlyChargeTitle => 'Charged for all booked hours';

  @override
  String get kHourlyChargeMessage =>
      'Ending the trip early doesn\'t lower the price.';

  @override
  String get kPickupLocationRequired => 'Please select a pickup location';

  @override
  String get kDropOffLocationRequired => 'Please select a drop-off location';

  @override
  String get kHoursRequired => 'Please select the hours';

  @override
  String get kPickupTimeRequired => 'Please select the pickup date & time';

  @override
  String get kTerminalRequired => 'Terminal number is required';

  @override
  String get kFlightNumberRequired => 'Flight number is required';

  @override
  String get kNoVehiclesTitle => 'No trips available';

  @override
  String get kNoVehiclesMessage =>
      'No vehicles are available for this trip. Try another time or trip type.';

  @override
  String get kRetry => 'Retry';

  @override
  String get kAddCardToBook => 'Add a payment card to book your trip.';

  @override
  String get kCardsLoadFailed => 'Couldn\'t load your cards';

  @override
  String get kCardHoldFailed =>
      'We couldn\'t hold the fare on your card. Please choose another card and try again.';

  @override
  String get kRideCancelledMessage => 'Your trip has been cancelled.';

  @override
  String get kBookingYourRide => 'Booking your ride…';

  @override
  String get kRideSummary => 'Trip Summary';

  @override
  String get kCustomerDetails => 'Customer Details';

  @override
  String get kCustomerName => 'Customer name';

  @override
  String get kNotesTitle => 'Notes';

  @override
  String get kNotes => 'Add a note for your driver (optional)';

  @override
  String get kPaymentStatus => 'Payment status';

  @override
  String get kPaymentOnHold => 'On hold';

  @override
  String get kPaymentPaid => 'Paid';

  @override
  String get kPaymentPending => 'Pending';

  @override
  String get kPaymentFailed => 'Failed';

  @override
  String get kDriverTip => 'Driver tip';

  @override
  String get kNoTip => 'No tip';

  @override
  String get kRefund => 'Refund';

  @override
  String get kNoRefund => 'No refund';

  @override
  String get kFullRefund => 'Full refund';

  @override
  String get kPartialRefund => 'Partial refund';

  @override
  String get kCancellationFeeCharged => 'Cancellation fee charged';

  @override
  String get kCancelledBy => 'Cancelled by';

  @override
  String get kCancelledOn => 'Cancelled on';

  @override
  String get kCancellationReason => 'Reason';

  @override
  String get kRefundAmount => 'Refund amount';

  @override
  String kPercentOfFare(num percent) {
    final intl.NumberFormat percentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String percentString = percentNumberFormat.format(percent);

    return '$percentString% of fare';
  }

  @override
  String get kHoldReleased => 'Card hold released';

  @override
  String get kHoldReleasedMessage =>
      'The amount held on your card was released. Your bank may take a few days to show it.';

  @override
  String kCancellationFeeChargedAmount(String amount) {
    return 'A cancellation fee of $amount was charged.';
  }

  @override
  String get kCancellationFeeUnpaid => 'Cancellation fee unpaid';

  @override
  String get kCancellationFeeUnpaidMessage =>
      'We couldn\'t charge the cancellation fee to your card. Please check your payment method.';

  @override
  String get kCancelledByYou => 'You';

  @override
  String get kCancelledByDriver => 'Driver';

  @override
  String get kCancelledBySupport => 'Lux Enroute support';

  @override
  String get kCancelledBySystem => 'Cancelled automatically';

  @override
  String get kOverdue => 'Overdue';

  @override
  String get kGoToRide => 'Go to Trip';

  @override
  String get kBookedOn => 'Booked On';

  @override
  String get kPickupTime => 'Pickup time';

  @override
  String get kCallDriver => 'Call driver';

  @override
  String get kCouldNotCall => 'Couldn\'t start the call';

  @override
  String get kChatPhoto => 'Photo';

  @override
  String get kConversationDeleted => 'Chat deleted';

  @override
  String get kDeleteConversationMessage =>
      'This chat will be removed from your list.';

  @override
  String get kDeleteConversationTitle => 'Delete chat?';

  @override
  String get kMessageNotSent => 'Not sent. Tap to retry';

  @override
  String get kMessages => 'Messages';

  @override
  String get kNoConversationsYet => 'No Conversations Yet!';

  @override
  String get kNow => 'Now';

  @override
  String get kOnline => 'Online';

  @override
  String get kSearchByName => 'Search by name';

  @override
  String get kSendMessage => 'Send message';

  @override
  String get kSendPhoto => 'Send a photo';

  @override
  String get kSending => 'Sending…';

  @override
  String get kToday => 'Today';

  @override
  String get kTypeMessage => 'Type a message…';

  @override
  String kUnreadCount(int count) {
    return '$count unread';
  }

  @override
  String get kYesDelete => 'Yes, Delete';

  @override
  String get kYesterday => 'Yesterday';

  @override
  String get kChatWithDriver => 'Chat with driver';

  @override
  String get kRideComplete => 'Your trip is complete!';

  @override
  String get kRateDriverMessage =>
      'Provide the ratings and reviews as per the experience in journey to Driver';

  @override
  String kRateStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get kTipForDriver => 'Tip for Driver';

  @override
  String get kOther => 'Other';

  @override
  String get kTipAmount => 'Tip amount';

  @override
  String get kTipAmountInvalid => 'Enter a tip amount above 0';

  @override
  String kTipAmountTooHigh(String amount) {
    return 'The maximum tip is $amount';
  }

  @override
  String get kFeedbackTitle => 'Give Feedback and Suggestion';

  @override
  String get kFeedbackHint => 'Share your feedback or suggestions (optional)';

  @override
  String get kSkip => 'Skip';

  @override
  String get kSubmit => 'Submit';

  @override
  String get kRatingSubmitted => 'Thanks for your feedback';

  @override
  String get kRateDriver => 'Rate your driver';

  @override
  String kBookedOnDate(String date) {
    return 'Booked on: $date';
  }

  @override
  String get kRideStarted => 'Trip started';

  @override
  String get kRideEnded => 'Trip ended';

  @override
  String get kYourRating => 'Your Rating';

  @override
  String get kRating => 'Rating';

  @override
  String get kRatingHighlights => 'Feedback';

  @override
  String get kRatingComments => 'Comments';

  @override
  String get kTipFailed => 'Tip not paid';

  @override
  String get kTipFailedMessage =>
      'We couldn\'t process your tip. Please try again later.';

  @override
  String get kRetryTip => 'Retry Tip';

  @override
  String get kTipPaid => 'Your tip was paid';

  @override
  String get kPayTip => 'Pay Tip';

  @override
  String get kTipUsesRideCard => 'The card used for this trip will be charged.';

  @override
  String get kVehicleInfo => 'Vehicle details';

  @override
  String get kRideInformation => 'Trip Information';

  @override
  String kInParentheses(String text) {
    return '($text)';
  }

  @override
  String kMaxCount(int count) {
    return 'Max $count';
  }

  @override
  String get kMaxPassengers => 'Passengers';

  @override
  String get kMaxLuggage => 'Luggage';

  @override
  String kFreeWaitMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes of free wait time',
      one: '1 minute of free wait time',
    );
    return '$_temp0';
  }

  @override
  String kMinBookingHours(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Book hourly from $countString hours',
      one: 'Book hourly from 1 hour',
    );
    return '$_temp0';
  }

  @override
  String kMaxBookingHours(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Book hourly up to $countString hours',
      one: 'Book hourly up to 1 hour',
    );
    return '$_temp0';
  }

  @override
  String kMilesIncludedPerHour(num miles) {
    final intl.NumberFormat milesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String milesString = milesNumberFormat.format(miles);

    return '$milesString miles included per hour';
  }

  @override
  String kHoursIncludeMiles(num count, num miles) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat milesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String milesString = milesNumberFormat.format(miles);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hours include $milesString miles',
      one: '1 hour includes $milesString miles',
    );
    return '$_temp0';
  }

  @override
  String get kIncludedMiles => 'Included miles';

  @override
  String kMilesCount(num miles) {
    final intl.NumberFormat milesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String milesString = milesNumberFormat.format(miles);

    return '$milesString miles';
  }

  @override
  String kBookingHoursRange(num min, num max) {
    final intl.NumberFormat minNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String minString = minNumberFormat.format(min);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Book hourly from $minString to $maxString hours';
  }

  @override
  String kAirportFreeWaitMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes of free wait time at airports',
      one: '1 minute of free wait time at airports',
    );
    return '$_temp0';
  }

  @override
  String get kAllInclusiveRates => 'All-inclusive rates';

  @override
  String get kFreeInternet => 'Free Internet';

  @override
  String get kProfessionalChauffeur => 'Professional Chauffeur';

  @override
  String get kFreeMeetAndGreet => 'Free meet and greet';

  @override
  String kMeetAndGreetFor(String amount) {
    return 'Meet and greet for $amount';
  }

  @override
  String kFreeCancellationBefore(String time) {
    return 'Free cancellation up until $time before pickup';
  }

  @override
  String kMinutesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String kHoursAndMinutes(String hours, String minutes) {
    return '$hours $minutes';
  }
}
