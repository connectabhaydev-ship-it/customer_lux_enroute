import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @kSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get kSomethingWentWrong;

  /// No description provided for @kYouAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get kYouAreOffline;

  /// No description provided for @kYouAreOnline.
  ///
  /// In en, this message translates to:
  /// **'You are back online'**
  String get kYouAreOnline;

  /// No description provided for @kSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get kSessionExpired;

  /// No description provided for @kSessionEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve Been Logged Out'**
  String get kSessionEndedTitle;

  /// No description provided for @kSessionEndedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. This can happen if your account was used on another device. Please log in again to continue.'**
  String get kSessionEndedMessage;

  /// No description provided for @kLogInAgain.
  ///
  /// In en, this message translates to:
  /// **'Log In Again'**
  String get kLogInAgain;

  /// No description provided for @kCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get kCancel;

  /// No description provided for @kPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get kPleaseWait;

  /// No description provided for @kOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get kOpenSettings;

  /// No description provided for @kUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get kUploadPhoto;

  /// No description provided for @kTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get kTakePhoto;

  /// No description provided for @kChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get kChooseFromGallery;

  /// No description provided for @kCropImage.
  ///
  /// In en, this message translates to:
  /// **'Crop Image'**
  String get kCropImage;

  /// Title of the settings dialog when camera access is off.
  ///
  /// In en, this message translates to:
  /// **'Turn On Camera Access'**
  String get kTurnOnCameraAccess;

  /// Title of the settings dialog when photo access is off.
  ///
  /// In en, this message translates to:
  /// **'Turn On Photo Access'**
  String get kTurnOnPhotoAccess;

  /// No description provided for @kCameraPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'The camera is off for LUX Enroute. Turn it on in Settings to take your photo.'**
  String get kCameraPermissionDescription;

  /// No description provided for @kPhotosPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Photo access is off for LUX Enroute. Turn it on in Settings to choose your photo.'**
  String get kPhotosPermissionDescription;

  /// No description provided for @kErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The connection timed out. Please check your internet connection.'**
  String get kErrorTimeout;

  /// No description provided for @kErrorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get kErrorNoInternet;

  /// No description provided for @kErrorBadCertificate.
  ///
  /// In en, this message translates to:
  /// **'The connection is not secure.'**
  String get kErrorBadCertificate;

  /// No description provided for @kErrorDataFormat.
  ///
  /// In en, this message translates to:
  /// **'Received data in an unexpected format.'**
  String get kErrorDataFormat;

  /// No description provided for @kErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The server is not responding ({statusCode}). Please try again in a moment.'**
  String kErrorServer(int statusCode);

  /// No description provided for @kErrorBadResponse.
  ///
  /// In en, this message translates to:
  /// **'Received an invalid response from the server ({statusCode}).'**
  String kErrorBadResponse(int statusCode);

  /// No description provided for @kEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get kEmailRequired;

  /// No description provided for @kInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get kInvalidEmail;

  /// No description provided for @kPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get kPasswordRequired;

  /// No description provided for @kInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters, include an uppercase letter, a number, and a special character'**
  String get kInvalidPassword;

  /// No description provided for @kConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get kConfirmPasswordRequired;

  /// No description provided for @kPasswordDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get kPasswordDoNotMatch;

  /// No description provided for @kNewPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'New password is required'**
  String get kNewPasswordRequired;

  /// No description provided for @kInvalidNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 8 characters, include an uppercase letter, a number, and a special character'**
  String get kInvalidNewPassword;

  /// No description provided for @kOldNewCannotBeSame.
  ///
  /// In en, this message translates to:
  /// **'New password cannot be the same as the old password'**
  String get kOldNewCannotBeSame;

  /// No description provided for @kNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get kNameRequired;

  /// No description provided for @kInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid name'**
  String get kInvalidName;

  /// No description provided for @kMobileNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get kMobileNumberRequired;

  /// No description provided for @kInvalidMobileForCountry.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid {country} phone number'**
  String kInvalidMobileForCountry(String country);

  /// No description provided for @kSelectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get kSelectCountry;

  /// No description provided for @kSearchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country or code'**
  String get kSearchCountry;

  /// No description provided for @kOtpRequired.
  ///
  /// In en, this message translates to:
  /// **'OTP is required'**
  String get kOtpRequired;

  /// No description provided for @kOtpWrongLength.
  ///
  /// In en, this message translates to:
  /// **'OTP must be {length} digits long'**
  String kOtpWrongLength(int length);

  /// No description provided for @kOtpDigitsOnly.
  ///
  /// In en, this message translates to:
  /// **'OTP must contain digits only'**
  String get kOtpDigitsOnly;

  /// No description provided for @kEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get kEmailAddress;

  /// No description provided for @kEnterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get kEnterYourEmail;

  /// No description provided for @kPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get kPassword;

  /// No description provided for @kEnterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get kEnterYourPassword;

  /// No description provided for @kShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get kShowPassword;

  /// No description provided for @kHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get kHidePassword;

  /// No description provided for @kConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get kConfirmPassword;

  /// No description provided for @kEnterConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get kEnterConfirmPassword;

  /// No description provided for @kVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get kVerificationCode;

  /// No description provided for @kPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get kPhoneNumber;

  /// No description provided for @kEnterYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get kEnterYourPhone;

  /// No description provided for @kResendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in'**
  String get kResendCodeIn;

  /// No description provided for @kResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get kResendCode;

  /// No description provided for @kEditPhoto.
  ///
  /// In en, this message translates to:
  /// **'Edit photo'**
  String get kEditPhoto;

  /// No description provided for @kWelcomeTitleStart.
  ///
  /// In en, this message translates to:
  /// **'Your trip,'**
  String get kWelcomeTitleStart;

  /// No description provided for @kWelcomeTitleAccent.
  ///
  /// In en, this message translates to:
  /// **'planned ahead'**
  String get kWelcomeTitleAccent;

  /// No description provided for @kWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule your pickup at least 2 hours in advance.'**
  String get kWelcomeSubtitle;

  /// No description provided for @kContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get kContinueWithEmail;

  /// No description provided for @kContinueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get kContinueWithApple;

  /// No description provided for @kContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get kContinueWithGoogle;

  /// No description provided for @kOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get kOr;

  /// No description provided for @kOrContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get kOrContinueWith;

  /// No description provided for @kApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get kApple;

  /// No description provided for @kGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get kGoogle;

  /// No description provided for @kComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get kComingSoon;

  /// No description provided for @kNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get kNoAccount;

  /// No description provided for @kSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get kSignUp;

  /// No description provided for @kHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get kHaveAccount;

  /// No description provided for @kLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get kLogIn;

  /// No description provided for @kSocialSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This sign-in option isn\'t available yet.'**
  String get kSocialSignInUnavailable;

  /// No description provided for @kSocialSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Please try again.'**
  String get kSocialSignInFailed;

  /// No description provided for @kAddPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Add your phone number'**
  String get kAddPhoneNumber;

  /// No description provided for @kAddPhoneNumberSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a verification code to finish creating your account.'**
  String get kAddPhoneNumberSubtitle;

  /// No description provided for @kCouldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get kCouldNotOpenLink;

  /// No description provided for @kWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get kWelcomeBack;

  /// No description provided for @kSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to plan your next trip.'**
  String get kSignInSubtitle;

  /// No description provided for @kForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get kForgotPassword;

  /// No description provided for @kLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get kLogin;

  /// No description provided for @kTermsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get kTermsAndConditions;

  /// No description provided for @kPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get kPrivacyPolicy;

  /// No description provided for @kCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get kCopyright;

  /// No description provided for @kHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get kHelp;

  /// No description provided for @kRefundPolicy.
  ///
  /// In en, this message translates to:
  /// **'Refund Policy'**
  String get kRefundPolicy;

  /// No description provided for @kDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get kDisclaimer;

  /// No description provided for @kPageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page'**
  String get kPageLoadFailed;

  /// No description provided for @kPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get kPageNotFound;

  /// No description provided for @kPageNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or is no longer available.'**
  String get kPageNotFoundMessage;

  /// No description provided for @kGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get kGoBack;

  /// No description provided for @kCreateYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get kCreateYourAccount;

  /// No description provided for @kCreateAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A few details, then you\'re ready to go.'**
  String get kCreateAccountSubtitle;

  /// No description provided for @kFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get kFullName;

  /// No description provided for @kEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get kEnterFullName;

  /// No description provided for @kAgreeToTermsPrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the '**
  String get kAgreeToTermsPrefix;

  /// No description provided for @kAgreeToTermsJoin.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get kAgreeToTermsJoin;

  /// No description provided for @kAgreeToTermsSuffix.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get kAgreeToTermsSuffix;

  /// No description provided for @kAcceptTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Terms and Conditions and Privacy Policy.'**
  String get kAcceptTermsRequired;

  /// No description provided for @kCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get kCreateAccount;

  /// No description provided for @kVerifyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get kVerifyYourEmail;

  /// No description provided for @kVerifyYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Verify your phone'**
  String get kVerifyYourPhone;

  /// No description provided for @kEnterCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the {length}-digit code sent to {destination}'**
  String kEnterCodeSentTo(int length, String destination);

  /// No description provided for @kVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get kVerify;

  /// No description provided for @kChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get kChangeEmail;

  /// No description provided for @kChangePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get kChangePhoneNumber;

  /// No description provided for @kForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account phone number and we\'ll send you a verification code.'**
  String get kForgotPasswordSubtitle;

  /// No description provided for @kSendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get kSendVerificationCode;

  /// No description provided for @kSetNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get kSetNewPassword;

  /// No description provided for @kSetNewPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password you haven\'t used before.'**
  String get kSetNewPasswordSubtitle;

  /// No description provided for @kResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get kResetPassword;

  /// No description provided for @kResetPasswordFootnote.
  ///
  /// In en, this message translates to:
  /// **'After resetting, sign in with your new password.'**
  String get kResetPasswordFootnote;

  /// No description provided for @kPasswordResetDone.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset. Please sign in.'**
  String get kPasswordResetDone;

  /// No description provided for @kPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Your password has been changed.'**
  String get kPasswordChanged;

  /// No description provided for @kHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get kHome;

  /// No description provided for @kTripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip History'**
  String get kTripHistory;

  /// No description provided for @kUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get kUpcoming;

  /// No description provided for @kPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get kPast;

  /// No description provided for @kNoUpcomingRides.
  ///
  /// In en, this message translates to:
  /// **'No upcoming trips'**
  String get kNoUpcomingRides;

  /// No description provided for @kNoUpcomingRidesMessage.
  ///
  /// In en, this message translates to:
  /// **'Plan your next trip at least 2 hours ahead. Your scheduled trips will appear here.'**
  String get kNoUpcomingRidesMessage;

  /// No description provided for @kNoPastRides.
  ///
  /// In en, this message translates to:
  /// **'No past trips'**
  String get kNoPastRides;

  /// No description provided for @kNoPastRidesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your completed trips will appear here.'**
  String get kNoPastRidesMessage;

  /// No description provided for @kPickupCaption.
  ///
  /// In en, this message translates to:
  /// **'PICKUP'**
  String get kPickupCaption;

  /// No description provided for @kDropOffCaption.
  ///
  /// In en, this message translates to:
  /// **'DROP-OFF'**
  String get kDropOffCaption;

  /// No description provided for @kViewTripDetails.
  ///
  /// In en, this message translates to:
  /// **'View trip details'**
  String get kViewTripDetails;

  /// No description provided for @kDriverPending.
  ///
  /// In en, this message translates to:
  /// **'Driver pending'**
  String get kDriverPending;

  /// No description provided for @kDriverAssigned.
  ///
  /// In en, this message translates to:
  /// **'Driver assigned'**
  String get kDriverAssigned;

  /// No description provided for @kDriverEnRoute.
  ///
  /// In en, this message translates to:
  /// **'Driver on the way'**
  String get kDriverEnRoute;

  /// No description provided for @kDriverArrived.
  ///
  /// In en, this message translates to:
  /// **'Driver arrived'**
  String get kDriverArrived;

  /// No description provided for @kTripOnTrip.
  ///
  /// In en, this message translates to:
  /// **'On trip'**
  String get kTripOnTrip;

  /// No description provided for @kTripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get kTripCompleted;

  /// No description provided for @kTripCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get kTripCancelled;

  /// No description provided for @kTripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip Details'**
  String get kTripDetails;

  /// Trip details: label of the booking's short code line.
  ///
  /// In en, this message translates to:
  /// **'Booking ID'**
  String get kBookingId;

  /// Trip details: label before the booking code in the overview card (the code follows in bold).
  ///
  /// In en, this message translates to:
  /// **'Booking ID: '**
  String get kBookingIdLabel;

  /// Trip details: label before the booking date in the overview card, below the booking ID (the date follows in bold).
  ///
  /// In en, this message translates to:
  /// **'Booked On: '**
  String get kBookedOnLabel;

  /// Trip details: label above the rider's note in the trip card.
  ///
  /// In en, this message translates to:
  /// **'Note:'**
  String get kNoteLabel;

  /// Trip details: title above the airport card (customer name, terminal, flight).
  ///
  /// In en, this message translates to:
  /// **'Airport Details'**
  String get kAirportDetails;

  /// No description provided for @kCancelRide.
  ///
  /// In en, this message translates to:
  /// **'Cancel Trip'**
  String get kCancelRide;

  /// No description provided for @kCancelRideMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this trip?'**
  String get kCancelRideMessage;

  /// No description provided for @kYesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get kYesCancel;

  /// No description provided for @kCancelRideTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this scheduled trip?'**
  String get kCancelRideTitle;

  /// No description provided for @kCancelRideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review any cancellation fee before confirming.'**
  String get kCancelRideSubtitle;

  /// No description provided for @kKeepMyRide.
  ///
  /// In en, this message translates to:
  /// **'Keep my trip'**
  String get kKeepMyRide;

  /// No description provided for @kConfirmCancellation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cancellation'**
  String get kConfirmCancellation;

  /// No description provided for @kCancelledRide.
  ///
  /// In en, this message translates to:
  /// **'Cancelled Trip'**
  String get kCancelledRide;

  /// No description provided for @kRideWasCancelled.
  ///
  /// In en, this message translates to:
  /// **'This trip was cancelled'**
  String get kRideWasCancelled;

  /// No description provided for @kNoCancellationCharge.
  ///
  /// In en, this message translates to:
  /// **'No cancellation charge'**
  String get kNoCancellationCharge;

  /// No description provided for @kBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get kBackToHome;

  /// No description provided for @kBackToWelcome.
  ///
  /// In en, this message translates to:
  /// **'Back to Welcome'**
  String get kBackToWelcome;

  /// No description provided for @kBackToPastRides.
  ///
  /// In en, this message translates to:
  /// **'Back to past trips'**
  String get kBackToPastRides;

  /// No description provided for @kViewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View Receipt'**
  String get kViewReceipt;

  /// No description provided for @kAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get kAmountPaid;

  /// No description provided for @kTripCaption.
  ///
  /// In en, this message translates to:
  /// **'TRIP'**
  String get kTripCaption;

  /// No description provided for @kRideFare.
  ///
  /// In en, this message translates to:
  /// **'Trip fare'**
  String get kRideFare;

  /// No description provided for @kTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get kTotalPaid;

  /// No description provided for @kReceiptHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help with this charge? Contact support from your trip details.'**
  String get kReceiptHelp;

  /// No description provided for @kBookRouteAgain.
  ///
  /// In en, this message translates to:
  /// **'Book this route again'**
  String get kBookRouteAgain;

  /// No description provided for @kDriverAssignmentPending.
  ///
  /// In en, this message translates to:
  /// **'Driver assignment pending'**
  String get kDriverAssignmentPending;

  /// No description provided for @kDriverAssignmentPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your request is received. We will notify you when a driver is assigned.'**
  String get kDriverAssignmentPendingMessage;

  /// No description provided for @kGetHelpWithRide.
  ///
  /// In en, this message translates to:
  /// **'Get help with this trip'**
  String get kGetHelpWithRide;

  /// No description provided for @kRideSupport.
  ///
  /// In en, this message translates to:
  /// **'Trip Support'**
  String get kRideSupport;

  /// No description provided for @kHowCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get kHowCanWeHelp;

  /// No description provided for @kSupportPickupOrDriver.
  ///
  /// In en, this message translates to:
  /// **'Pickup or driver issue'**
  String get kSupportPickupOrDriver;

  /// No description provided for @kSupportPickupOrDriverHint.
  ///
  /// In en, this message translates to:
  /// **'Get help with your scheduled trip.'**
  String get kSupportPickupOrDriverHint;

  /// No description provided for @kSupportFarePayment.
  ///
  /// In en, this message translates to:
  /// **'Fare, payment or cancellation'**
  String get kSupportFarePayment;

  /// No description provided for @kSupportFarePaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Include the booking reference with your support request.'**
  String get kSupportFarePaymentHint;

  /// No description provided for @kBackToTripDetails.
  ///
  /// In en, this message translates to:
  /// **'Back to trip details'**
  String get kBackToTripDetails;

  /// No description provided for @kMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get kMoreOptions;

  /// No description provided for @kTripDurationDistance.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min - {distance} {unit}'**
  String kTripDurationDistance(int minutes, String distance, String unit);

  /// No description provided for @kDistanceUnitMiles.
  ///
  /// In en, this message translates to:
  /// **'mi'**
  String get kDistanceUnitMiles;

  /// No description provided for @kDistanceUnitKilometres.
  ///
  /// In en, this message translates to:
  /// **'Km'**
  String get kDistanceUnitKilometres;

  /// Hourly ride: pickup date and time, then the booked hours, e.g. "Tue, 13 Oct · 9:00 AM · 3 hours".
  ///
  /// In en, this message translates to:
  /// **'{dateTime} · {hours}'**
  String kTripDateTimeHours(String dateTime, String hours);

  /// No description provided for @kTripDateTime.
  ///
  /// In en, this message translates to:
  /// **'{date} · {time}'**
  String kTripDateTime(String date, String time);

  /// No description provided for @kProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get kProfile;

  /// No description provided for @kLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get kLogout;

  /// No description provided for @kPersonalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get kPersonalDetails;

  /// No description provided for @kEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get kEdit;

  /// No description provided for @kEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get kEditProfile;

  /// No description provided for @kSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get kSaveChanges;

  /// No description provided for @kProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your profile has been updated.'**
  String get kProfileUpdated;

  /// No description provided for @kProfilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your profile photo has been updated.'**
  String get kProfilePhotoUpdated;

  /// No description provided for @kCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get kCardNumber;

  /// No description provided for @kCardNumberHint.
  ///
  /// In en, this message translates to:
  /// **'xxxx-xxxx-xxxx-xxxx'**
  String get kCardNumberHint;

  /// No description provided for @kCardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Card Holder Name'**
  String get kCardHolderName;

  /// No description provided for @kEnterCardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Enter Card Holder Name'**
  String get kEnterCardHolderName;

  /// No description provided for @kExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get kExpiryDate;

  /// No description provided for @kExpiryDateHint.
  ///
  /// In en, this message translates to:
  /// **'MM-YYYY'**
  String get kExpiryDateHint;

  /// No description provided for @kCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get kCvv;

  /// No description provided for @kCvvHint.
  ///
  /// In en, this message translates to:
  /// **'xxx'**
  String get kCvvHint;

  /// No description provided for @kCardNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Card number is required'**
  String get kCardNumberRequired;

  /// No description provided for @kInvalidCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid card number'**
  String get kInvalidCardNumber;

  /// No description provided for @kCardHolderNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Card holder name is required'**
  String get kCardHolderNameRequired;

  /// No description provided for @kInvalidCardHolderName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid card holder name'**
  String get kInvalidCardHolderName;

  /// No description provided for @kExpiryDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Expiry date is required'**
  String get kExpiryDateRequired;

  /// No description provided for @kInvalidExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Please enter the expiry date as MM-YYYY'**
  String get kInvalidExpiryDate;

  /// No description provided for @kCardExpired.
  ///
  /// In en, this message translates to:
  /// **'This card has expired'**
  String get kCardExpired;

  /// No description provided for @kCvvRequired.
  ///
  /// In en, this message translates to:
  /// **'CVV is required'**
  String get kCvvRequired;

  /// No description provided for @kInvalidCvv.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid CVV'**
  String get kInvalidCvv;

  /// No description provided for @kChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get kChangePassword;

  /// No description provided for @kCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get kCurrentPassword;

  /// No description provided for @kNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get kNewPassword;

  /// No description provided for @kConfirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get kConfirmNewPassword;

  /// No description provided for @kPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get kPayment;

  /// No description provided for @kAddCard.
  ///
  /// In en, this message translates to:
  /// **'Add card'**
  String get kAddCard;

  /// No description provided for @kNoSavedCards.
  ///
  /// In en, this message translates to:
  /// **'No Saved Cards'**
  String get kNoSavedCards;

  /// No description provided for @kNoSavedCardsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a card to pay for your trips faster'**
  String get kNoSavedCardsMessage;

  /// No description provided for @kAddYourCard.
  ///
  /// In en, this message translates to:
  /// **'Add your card'**
  String get kAddYourCard;

  /// No description provided for @kCardSchemeVisa.
  ///
  /// In en, this message translates to:
  /// **'Visa'**
  String get kCardSchemeVisa;

  /// No description provided for @kCardSchemeMastercard.
  ///
  /// In en, this message translates to:
  /// **'Mastercard'**
  String get kCardSchemeMastercard;

  /// No description provided for @kCardSchemeAmex.
  ///
  /// In en, this message translates to:
  /// **'American Express'**
  String get kCardSchemeAmex;

  /// No description provided for @kCardSchemeDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get kCardSchemeDiscover;

  /// No description provided for @kCardSchemeDinersClub.
  ///
  /// In en, this message translates to:
  /// **'Diners Club'**
  String get kCardSchemeDinersClub;

  /// No description provided for @kCardSchemeJcb.
  ///
  /// In en, this message translates to:
  /// **'JCB'**
  String get kCardSchemeJcb;

  /// No description provided for @kCardSchemeUnionPay.
  ///
  /// In en, this message translates to:
  /// **'UnionPay'**
  String get kCardSchemeUnionPay;

  /// No description provided for @kCardSchemeCartesBancaires.
  ///
  /// In en, this message translates to:
  /// **'Cartes Bancaires'**
  String get kCardSchemeCartesBancaires;

  /// No description provided for @kCardSchemeEftposAu.
  ///
  /// In en, this message translates to:
  /// **'eftpos Australia'**
  String get kCardSchemeEftposAu;

  /// No description provided for @kCardSchemeInterac.
  ///
  /// In en, this message translates to:
  /// **'Interac'**
  String get kCardSchemeInterac;

  /// No description provided for @kCardSchemeOther.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get kCardSchemeOther;

  /// No description provided for @kCardAdded.
  ///
  /// In en, this message translates to:
  /// **'Card added'**
  String get kCardAdded;

  /// A saved card's expiry on its row: "Exp 12/30".
  ///
  /// In en, this message translates to:
  /// **'Exp {date}'**
  String kCardExpiry(String date);

  /// No description provided for @kCardRemoved.
  ///
  /// In en, this message translates to:
  /// **'Card removed'**
  String get kCardRemoved;

  /// No description provided for @kRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get kRemove;

  /// No description provided for @kRemoveCard.
  ///
  /// In en, this message translates to:
  /// **'Remove card'**
  String get kRemoveCard;

  /// No description provided for @kRemoveCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Card?'**
  String get kRemoveCardTitle;

  /// No description provided for @kRemoveCardMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this card?'**
  String get kRemoveCardMessage;

  /// No description provided for @kDefaultCard.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get kDefaultCard;

  /// No description provided for @kSetAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get kSetAsDefault;

  /// No description provided for @kDefaultCardSet.
  ///
  /// In en, this message translates to:
  /// **'Default card updated'**
  String get kDefaultCardSet;

  /// No description provided for @kCardFundingCredit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get kCardFundingCredit;

  /// No description provided for @kCardFundingDebit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get kCardFundingDebit;

  /// No description provided for @kDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get kDeleteAccount;

  /// No description provided for @kDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get kDeleteAccountTitle;

  /// No description provided for @kDeleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account?'**
  String get kDeleteAccountMessage;

  /// No description provided for @kAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get kAccountDeleted;

  /// No description provided for @kLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaving Already?'**
  String get kLogoutTitle;

  /// No description provided for @kLogoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out of your account?'**
  String get kLogoutMessage;

  /// No description provided for @kGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get kGoodMorning;

  /// No description provided for @kGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get kGoodAfternoon;

  /// No description provided for @kGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get kGoodEvening;

  /// No description provided for @kGreetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String kGreetingWithName(String greeting, String name);

  /// No description provided for @kNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get kNotifications;

  /// No description provided for @kWhereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get kWhereTo;

  /// No description provided for @kBookByTheHour.
  ///
  /// In en, this message translates to:
  /// **'Book by the hour'**
  String get kBookByTheHour;

  /// No description provided for @kEnterDropOffLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter Drop-off Location'**
  String get kEnterDropOffLocation;

  /// No description provided for @kDropOffHintAirport.
  ///
  /// In en, this message translates to:
  /// **'Heading to the airport?'**
  String get kDropOffHintAirport;

  /// No description provided for @kDropOffHintHotel.
  ///
  /// In en, this message translates to:
  /// **'Back to your hotel?'**
  String get kDropOffHintHotel;

  /// No description provided for @kDropOffHintMeeting.
  ///
  /// In en, this message translates to:
  /// **'Off to a meeting?'**
  String get kDropOffHintMeeting;

  /// No description provided for @kDropOffHintDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner tonight?'**
  String get kDropOffHintDinner;

  /// No description provided for @kPickupDropOff.
  ///
  /// In en, this message translates to:
  /// **'Pickup / Drop-off'**
  String get kPickupDropOff;

  /// No description provided for @kOptionForHourly.
  ///
  /// In en, this message translates to:
  /// **'Option for Hourly'**
  String get kOptionForHourly;

  /// No description provided for @kEnterPickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Enter Pickup Location'**
  String get kEnterPickupLocation;

  /// No description provided for @kSelectHours.
  ///
  /// In en, this message translates to:
  /// **'Select Hours'**
  String get kSelectHours;

  /// No description provided for @kSelectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Select Date & Time'**
  String get kSelectDateTime;

  /// No description provided for @kIncludingKidsBoosterSeat.
  ///
  /// In en, this message translates to:
  /// **'Including Kids booster seat'**
  String get kIncludingKidsBoosterSeat;

  /// No description provided for @kIsAirportPickupLocation.
  ///
  /// In en, this message translates to:
  /// **'Is it Airport Pickup Location'**
  String get kIsAirportPickupLocation;

  /// No description provided for @kEnterTerminalNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Terminal Number'**
  String get kEnterTerminalNumber;

  /// No description provided for @kEnterFlightNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter Flight Number'**
  String get kEnterFlightNumber;

  /// No description provided for @kMeetAndGreetService.
  ///
  /// In en, this message translates to:
  /// **'Meet & Greet Service'**
  String get kMeetAndGreetService;

  /// No description provided for @kTerminalNumber.
  ///
  /// In en, this message translates to:
  /// **'Terminal Number'**
  String get kTerminalNumber;

  /// No description provided for @kFlightNumber.
  ///
  /// In en, this message translates to:
  /// **'Flight Number'**
  String get kFlightNumber;

  /// No description provided for @kContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get kContinue;

  /// No description provided for @kChooseLocations.
  ///
  /// In en, this message translates to:
  /// **'Choose Locations'**
  String get kChooseLocations;

  /// No description provided for @kChooseRide.
  ///
  /// In en, this message translates to:
  /// **'Choose Vehicle'**
  String get kChooseRide;

  /// No description provided for @kEstimatedFare.
  ///
  /// In en, this message translates to:
  /// **'(Estimated Fare)'**
  String get kEstimatedFare;

  /// No description provided for @kEstimatingFare.
  ///
  /// In en, this message translates to:
  /// **'Estimating fare…'**
  String get kEstimatingFare;

  /// No description provided for @kFareUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get a price for this trip. We\'re trying again. Please wait a moment or choose another vehicle.'**
  String get kFareUnavailable;

  /// No description provided for @kFareBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Fare Breakdown'**
  String get kFareBreakdown;

  /// No description provided for @kCancellationChargesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellation Charges'**
  String get kCancellationChargesTitle;

  /// No description provided for @kTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get kTotal;

  /// No description provided for @kSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get kSubtotal;

  /// No description provided for @kBaseFare.
  ///
  /// In en, this message translates to:
  /// **'Base fare'**
  String get kBaseFare;

  /// No description provided for @kDistanceFare.
  ///
  /// In en, this message translates to:
  /// **'Distance fare'**
  String get kDistanceFare;

  /// No description provided for @kMinimumFare.
  ///
  /// In en, this message translates to:
  /// **'Minimum fare'**
  String get kMinimumFare;

  /// No description provided for @kHourlyFare.
  ///
  /// In en, this message translates to:
  /// **'Hourly fare'**
  String get kHourlyFare;

  /// No description provided for @kAirportFee.
  ///
  /// In en, this message translates to:
  /// **'Airport fee'**
  String get kAirportFee;

  /// No description provided for @kWaitingCharges.
  ///
  /// In en, this message translates to:
  /// **'Waiting charges'**
  String get kWaitingCharges;

  /// No description provided for @kCouponDiscount.
  ///
  /// In en, this message translates to:
  /// **'Coupon discount'**
  String get kCouponDiscount;

  /// No description provided for @kReferralDiscount.
  ///
  /// In en, this message translates to:
  /// **'Referral discount'**
  String get kReferralDiscount;

  /// No description provided for @kCancellationCharges.
  ///
  /// In en, this message translates to:
  /// **'Cancellation charges'**
  String get kCancellationCharges;

  /// No description provided for @kRideBooked.
  ///
  /// In en, this message translates to:
  /// **'Your {vehicle} Ride is booked.'**
  String kRideBooked(String vehicle);

  /// No description provided for @kPickupDate.
  ///
  /// In en, this message translates to:
  /// **'Pickup date'**
  String get kPickupDate;

  /// No description provided for @kBookACar.
  ///
  /// In en, this message translates to:
  /// **'Book a Car'**
  String get kBookACar;

  /// No description provided for @kScheduleYourRideNow.
  ///
  /// In en, this message translates to:
  /// **'Schedule your trip now'**
  String get kScheduleYourRideNow;

  /// No description provided for @kPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup:'**
  String get kPickupLabel;

  /// No description provided for @kDateAtTime.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String kDateAtTime(String date, String time);

  /// No description provided for @kSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get kSchedule;

  /// No description provided for @kPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get kPreviousMonth;

  /// No description provided for @kNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get kNextMonth;

  /// No description provided for @kCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current Location'**
  String get kCurrentLocation;

  /// No description provided for @kFetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching location…'**
  String get kFetchingLocation;

  /// No description provided for @kWhereAreYouGoing.
  ///
  /// In en, this message translates to:
  /// **'Where are you going?'**
  String get kWhereAreYouGoing;

  /// No description provided for @kRecentDestinations.
  ///
  /// In en, this message translates to:
  /// **'Recent Destinations'**
  String get kRecentDestinations;

  /// No description provided for @kRemoveAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Address?'**
  String get kRemoveAddressTitle;

  /// No description provided for @kRemoveAddressMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this address from your recent destinations?'**
  String get kRemoveAddressMessage;

  /// No description provided for @kAddressRemoved.
  ///
  /// In en, this message translates to:
  /// **'Address removed'**
  String get kAddressRemoved;

  /// No description provided for @kSelectOnMap.
  ///
  /// In en, this message translates to:
  /// **'Select on map'**
  String get kSelectOnMap;

  /// No description provided for @kSelectYourLocation.
  ///
  /// In en, this message translates to:
  /// **'Select your location'**
  String get kSelectYourLocation;

  /// No description provided for @kChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get kChange;

  /// No description provided for @kNewEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'New email address'**
  String get kNewEmailAddress;

  /// No description provided for @kChangeEmailHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a code to your new email to verify it.'**
  String get kChangeEmailHint;

  /// No description provided for @kChangePhoneHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a code to your new phone number to verify it.'**
  String get kChangePhoneHint;

  /// No description provided for @kSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send Code'**
  String get kSendCode;

  /// No description provided for @kNewUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'New Update Available'**
  String get kNewUpdateAvailable;

  /// No description provided for @kNewUpdateAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version of LUX Enroute is here! Update now for improved performance, new features, and a smoother trip experience.'**
  String get kNewUpdateAvailableMessage;

  /// No description provided for @kUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update Now'**
  String get kUpdateNow;

  /// No description provided for @kUpdateLater.
  ///
  /// In en, this message translates to:
  /// **'Update Later'**
  String get kUpdateLater;

  /// No description provided for @kEditNumber.
  ///
  /// In en, this message translates to:
  /// **'Edit number'**
  String get kEditNumber;

  /// No description provided for @kEditEmail.
  ///
  /// In en, this message translates to:
  /// **'Edit email'**
  String get kEditEmail;

  /// No description provided for @kSelectPickup.
  ///
  /// In en, this message translates to:
  /// **'Select Pickup'**
  String get kSelectPickup;

  /// No description provided for @kSelectDrop.
  ///
  /// In en, this message translates to:
  /// **'Select Drop'**
  String get kSelectDrop;

  /// No description provided for @kAddressNotFound.
  ///
  /// In en, this message translates to:
  /// **'No address here. Move the pin a little.'**
  String get kAddressNotFound;

  /// No description provided for @kMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get kMyLocation;

  /// No description provided for @kRecenterMap.
  ///
  /// In en, this message translates to:
  /// **'Re-center map'**
  String get kRecenterMap;

  /// No description provided for @kOpenInGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get kOpenInGoogleMaps;

  /// No description provided for @kLocationPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Location is off, so we can\'t set your pickup to where you are. Turn it on in Settings to use your current location.'**
  String get kLocationPermissionMessage;

  /// Title of the dialogs that ask for location.
  ///
  /// In en, this message translates to:
  /// **'Turn On Location'**
  String get kTurnOnLocation;

  /// Why location is needed, shown before the system prompt.
  ///
  /// In en, this message translates to:
  /// **'Set your pickup to where you are in one tap, without typing the address.'**
  String get kLocationRationaleMessage;

  /// Title of the dialogs that ask for notifications.
  ///
  /// In en, this message translates to:
  /// **'Turn On Notifications'**
  String get kTurnOnNotifications;

  /// Why notifications are needed, shown before the system prompt.
  ///
  /// In en, this message translates to:
  /// **'Know when your chauffeur accepts, is on the way and has arrived, and never miss a message, even when the app is closed.'**
  String get kNotificationRationaleMessage;

  /// Notifications refused for good: asks to turn them on in Settings.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so you could miss ride updates and chauffeur messages. Turn them on in Settings to stay informed.'**
  String get kNotificationPermissionMessage;

  /// System notification settings: name of the channel for ride updates.
  ///
  /// In en, this message translates to:
  /// **'Trip updates'**
  String get kNotificationChannelBookings;

  /// System notification settings: description of the ride updates channel.
  ///
  /// In en, this message translates to:
  /// **'Driver assigned, arrival and trip status updates.'**
  String get kNotificationChannelBookingsDescription;

  /// System notification settings: name of the channel for other notifications.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get kNotificationChannelGeneral;

  /// System notification settings: description of the general channel.
  ///
  /// In en, this message translates to:
  /// **'Account updates, offers and announcements.'**
  String get kNotificationChannelGeneralDescription;

  /// Hourly ride: an hours option, e.g. "3 hours".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String kHoursOption(num count);

  /// Floating ride card: booking type of an hourly ride with its booked hours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hourly · 1 hour} other{Hourly · {count} hours}}'**
  String kHourlyRideHours(num count);

  /// Where to? (hourly): warning title.
  ///
  /// In en, this message translates to:
  /// **'Charged for all booked hours'**
  String get kHourlyChargeTitle;

  /// Where to? (hourly): warning message.
  ///
  /// In en, this message translates to:
  /// **'Ending the trip early doesn\'t lower the price.'**
  String get kHourlyChargeMessage;

  /// Where to?: pickup missing.
  ///
  /// In en, this message translates to:
  /// **'Please select a pickup location'**
  String get kPickupLocationRequired;

  /// Where to?: drop-off missing.
  ///
  /// In en, this message translates to:
  /// **'Please select a drop-off location'**
  String get kDropOffLocationRequired;

  /// Where to?: hourly ride without hours.
  ///
  /// In en, this message translates to:
  /// **'Please select the hours'**
  String get kHoursRequired;

  /// Where to?: pickup time missing.
  ///
  /// In en, this message translates to:
  /// **'Please select the pickup date & time'**
  String get kPickupTimeRequired;

  /// Where to?: airport pickup without terminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal number is required'**
  String get kTerminalRequired;

  /// Where to?: airport pickup without flight number.
  ///
  /// In en, this message translates to:
  /// **'Flight number is required'**
  String get kFlightNumberRequired;

  /// Choose your Ride: no vehicle for the trip.
  ///
  /// In en, this message translates to:
  /// **'No trips available'**
  String get kNoVehiclesTitle;

  /// Choose your Ride: empty message.
  ///
  /// In en, this message translates to:
  /// **'No vehicles are available for this trip. Try another time or trip type.'**
  String get kNoVehiclesMessage;

  /// Retry button.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get kRetry;

  /// Ride Summary: toast if Continue runs without a card.
  ///
  /// In en, this message translates to:
  /// **'Add a payment card to book your trip.'**
  String get kAddCardToBook;

  /// Ride Summary: payment slot when the card list failed to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your cards'**
  String get kCardsLoadFailed;

  /// Book Now: the card hold failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t hold the fare on your card. Please choose another card and try again.'**
  String get kCardHoldFailed;

  /// Cancel Ride: success toast when the server sends no message.
  ///
  /// In en, this message translates to:
  /// **'Your trip has been cancelled.'**
  String get kRideCancelledMessage;

  /// Ride Summary: blocking loader text while the booking (and payment hold) is created.
  ///
  /// In en, this message translates to:
  /// **'Booking your ride…'**
  String get kBookingYourRide;

  /// Ride Summary: app bar title.
  ///
  /// In en, this message translates to:
  /// **'Trip Summary'**
  String get kRideSummary;

  /// Ride Summary: section title.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get kCustomerDetails;

  /// Ride Summary: customer name field hint.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get kCustomerName;

  /// Ride Summary: title above the note field.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get kNotesTitle;

  /// Ride Summary: note for the driver, field hint.
  ///
  /// In en, this message translates to:
  /// **'Add a note for your driver (optional)'**
  String get kNotes;

  /// No description provided for @kPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get kPaymentStatus;

  /// No description provided for @kPaymentOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get kPaymentOnHold;

  /// No description provided for @kPaymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get kPaymentPaid;

  /// No description provided for @kPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get kPaymentPending;

  /// No description provided for @kPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get kPaymentFailed;

  /// No description provided for @kDriverTip.
  ///
  /// In en, this message translates to:
  /// **'Driver tip'**
  String get kDriverTip;

  /// No description provided for @kNoTip.
  ///
  /// In en, this message translates to:
  /// **'No tip'**
  String get kNoTip;

  /// No description provided for @kRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get kRefund;

  /// No description provided for @kNoRefund.
  ///
  /// In en, this message translates to:
  /// **'No refund'**
  String get kNoRefund;

  /// No description provided for @kFullRefund.
  ///
  /// In en, this message translates to:
  /// **'Full refund'**
  String get kFullRefund;

  /// No description provided for @kPartialRefund.
  ///
  /// In en, this message translates to:
  /// **'Partial refund'**
  String get kPartialRefund;

  /// No description provided for @kCancellationFeeCharged.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee charged'**
  String get kCancellationFeeCharged;

  /// No description provided for @kCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by'**
  String get kCancelledBy;

  /// No description provided for @kCancelledOn.
  ///
  /// In en, this message translates to:
  /// **'Cancelled on'**
  String get kCancelledOn;

  /// No description provided for @kCancellationReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get kCancellationReason;

  /// No description provided for @kRefundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund amount'**
  String get kRefundAmount;

  /// No description provided for @kPercentOfFare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of fare'**
  String kPercentOfFare(num percent);

  /// No description provided for @kHoldReleased.
  ///
  /// In en, this message translates to:
  /// **'Card hold released'**
  String get kHoldReleased;

  /// No description provided for @kHoldReleasedMessage.
  ///
  /// In en, this message translates to:
  /// **'The amount held on your card was released. Your bank may take a few days to show it.'**
  String get kHoldReleasedMessage;

  /// No description provided for @kCancellationFeeChargedAmount.
  ///
  /// In en, this message translates to:
  /// **'A cancellation fee of {amount} was charged.'**
  String kCancellationFeeChargedAmount(String amount);

  /// No description provided for @kCancellationFeeUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee unpaid'**
  String get kCancellationFeeUnpaid;

  /// No description provided for @kCancellationFeeUnpaidMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t charge the cancellation fee to your card. Please check your payment method.'**
  String get kCancellationFeeUnpaidMessage;

  /// No description provided for @kCancelledByYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get kCancelledByYou;

  /// No description provided for @kCancelledByDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get kCancelledByDriver;

  /// No description provided for @kCancelledBySupport.
  ///
  /// In en, this message translates to:
  /// **'Lux Enroute support'**
  String get kCancelledBySupport;

  /// No description provided for @kCancelledBySystem.
  ///
  /// In en, this message translates to:
  /// **'Cancelled automatically'**
  String get kCancelledBySystem;

  /// Chip on an upcoming ride still not started 15+ minutes after pickup.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get kOverdue;

  /// Trip Details: opens Active Ride once a driver is assigned.
  ///
  /// In en, this message translates to:
  /// **'Go to Trip'**
  String get kGoToRide;

  /// Active Ride: label of the date the ride was booked.
  ///
  /// In en, this message translates to:
  /// **'Booked On'**
  String get kBookedOn;

  /// Active Ride: label of the scheduled pickup time.
  ///
  /// In en, this message translates to:
  /// **'Pickup time'**
  String get kPickupTime;

  /// Active Ride: call button tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Call driver'**
  String get kCallDriver;

  /// Active Ride: toast when the phone app could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the call'**
  String get kCouldNotCall;

  /// Chat: screen-reader label of a photo message, and the inbox preview of one.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get kChatPhoto;

  /// Conversations: toast after a delete when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Chat deleted'**
  String get kConversationDeleted;

  /// Conversations: delete confirmation message.
  ///
  /// In en, this message translates to:
  /// **'This chat will be removed from your list.'**
  String get kDeleteConversationMessage;

  /// Conversations: delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete chat?'**
  String get kDeleteConversationTitle;

  /// Chat: under our message when it could not be sent.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to retry'**
  String get kMessageNotSent;

  /// Settings row and Conversations screen title.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get kMessages;

  /// Chat: empty state title when there are no messages.
  ///
  /// In en, this message translates to:
  /// **'No Conversations Yet!'**
  String get kNoConversationsYet;

  /// Chat: time under a message sent less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get kNow;

  /// Chat: app bar subtitle while the other person has the chat open.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get kOnline;

  /// Conversations: search field hint.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get kSearchByName;

  /// Chat: send button tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get kSendMessage;

  /// Chat: attach button tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get kSendPhoto;

  /// Chat: under our message until the broker confirms it.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get kSending;

  /// Chat: day divider for today (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get kToday;

  /// Chat: composer hint.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get kTypeMessage;

  /// Screen-reader label of an unread badge.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String kUnreadCount(int count);

  /// Conversations: confirm delete button.
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete'**
  String get kYesDelete;

  /// Chat: day divider for yesterday (shown in capitals).
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get kYesterday;

  /// Screen-reader label and tooltip of the chat button on Active Ride.
  ///
  /// In en, this message translates to:
  /// **'Chat with driver'**
  String get kChatWithDriver;

  /// Rate Driver: card title.
  ///
  /// In en, this message translates to:
  /// **'Your trip is complete!'**
  String get kRideComplete;

  /// Rate Driver: card message.
  ///
  /// In en, this message translates to:
  /// **'Provide the ratings and reviews as per the experience in journey to Driver'**
  String get kRateDriverMessage;

  /// Rating bar: star tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String kRateStars(int count);

  /// Rate Driver: tip section title.
  ///
  /// In en, this message translates to:
  /// **'Tip for Driver'**
  String get kTipForDriver;

  /// Rate Driver: tip chip for a custom amount.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get kOther;

  /// Rate Driver: hint of the custom tip field.
  ///
  /// In en, this message translates to:
  /// **'Tip amount'**
  String get kTipAmount;

  /// Rate Driver: custom tip validation error.
  ///
  /// In en, this message translates to:
  /// **'Enter a tip amount above 0'**
  String get kTipAmountInvalid;

  /// Rate Driver, Retry Tip: error when the tip is above the limit.
  ///
  /// In en, this message translates to:
  /// **'The maximum tip is {amount}'**
  String kTipAmountTooHigh(String amount);

  /// Rate Driver: remarks field title.
  ///
  /// In en, this message translates to:
  /// **'Give Feedback and Suggestion'**
  String get kFeedbackTitle;

  /// Rate Driver: remarks field hint.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback or suggestions (optional)'**
  String get kFeedbackHint;

  /// Rate Driver: skips rating the driver.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get kSkip;

  /// Rate Driver: sends the rating.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get kSubmit;

  /// Rate Driver: toast after the rating is sent, when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback'**
  String get kRatingSubmitted;

  /// Active Ride: opens Rate Driver once the ride is completed.
  ///
  /// In en, this message translates to:
  /// **'Rate your driver'**
  String get kRateDriver;

  /// Rate Driver: when the ride was booked.
  ///
  /// In en, this message translates to:
  /// **'Booked on: {date}'**
  String kBookedOnDate(String date);

  /// Trip Details: when the ride started.
  ///
  /// In en, this message translates to:
  /// **'Trip started'**
  String get kRideStarted;

  /// Trip Details: when the ride ended.
  ///
  /// In en, this message translates to:
  /// **'Trip ended'**
  String get kRideEnded;

  /// Trip Details: title of the rider's rating section.
  ///
  /// In en, this message translates to:
  /// **'Your Rating'**
  String get kYourRating;

  /// Trip Details: label of the stars given.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get kRating;

  /// Trip Details: label of the feedback questions the rider picked.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get kRatingHighlights;

  /// Trip Details: label of the rider's remarks.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get kRatingComments;

  /// Trip Details: title of the failed tip notice.
  ///
  /// In en, this message translates to:
  /// **'Tip not paid'**
  String get kTipFailed;

  /// Trip Details: failed tip notice and toast when the server gives no reason.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t process your tip. Please try again later.'**
  String get kTipFailedMessage;

  /// Trip Details: button that charges a failed tip again.
  ///
  /// In en, this message translates to:
  /// **'Retry Tip'**
  String get kRetryTip;

  /// Trip Details: toast after a tip retry when the server sends only Success.
  ///
  /// In en, this message translates to:
  /// **'Your tip was paid'**
  String get kTipPaid;

  /// Retry Tip sheet: sends the chosen amount and card.
  ///
  /// In en, this message translates to:
  /// **'Pay Tip'**
  String get kPayTip;

  /// Retry Tip sheet: shown when no saved card can be listed.
  ///
  /// In en, this message translates to:
  /// **'The card used for this trip will be charged.'**
  String get kTipUsesRideCard;

  /// Tooltip of the ⓘ on a Choose Ride card; opens the vehicle info dialog.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get kVehicleInfo;

  /// Title of the vehicle info dialog on Choose Ride.
  ///
  /// In en, this message translates to:
  /// **'Trip Information'**
  String get kRideInformation;

  /// Wraps a sub-label in parentheses, e.g. the vehicle tagline or '(Passengers)'.
  ///
  /// In en, this message translates to:
  /// **'({text})'**
  String kInParentheses(String text);

  /// Vehicle info: passenger or luggage capacity.
  ///
  /// In en, this message translates to:
  /// **'Max {count}'**
  String kMaxCount(int count);

  /// Vehicle info: label under the passenger capacity, and its icon's screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get kMaxPassengers;

  /// Vehicle info: label under the luggage capacity, and its icon's screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Luggage'**
  String get kMaxLuggage;

  /// Vehicle info perk from the vehicle's free waiting minutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute of free wait time} other{{count} minutes of free wait time}}'**
  String kFreeWaitMinutes(num count);

  /// Vehicle info perk from the vehicle's minimum hourly booking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Book hourly from 1 hour} other{Book hourly from {count} hours}}'**
  String kMinBookingHours(num count);

  /// Vehicle info perk from the vehicle's maximum hourly booking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Book hourly up to 1 hour} other{Book hourly up to {count} hours}}'**
  String kMaxBookingHours(num count);

  /// Hourly ride: miles included for each booked hour (admin setting).
  ///
  /// In en, this message translates to:
  /// **'{miles} miles included per hour'**
  String kMilesIncludedPerHour(num miles);

  /// Hourly ride: an hours option with the miles included, e.g. "3 hours include 60 miles".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour includes {miles} miles} other{{count} hours include {miles} miles}}'**
  String kHoursIncludeMiles(num count, num miles);

  /// Trip details: label of the miles included on an hourly ride.
  ///
  /// In en, this message translates to:
  /// **'Included miles'**
  String get kIncludedMiles;

  /// A distance in miles, e.g. "60 miles".
  ///
  /// In en, this message translates to:
  /// **'{miles} miles'**
  String kMilesCount(num miles);

  /// Vehicle info perk: the vehicle's minimum and maximum hourly booking on one line.
  ///
  /// In en, this message translates to:
  /// **'Book hourly from {min} to {max} hours'**
  String kBookingHoursRange(num min, num max);

  /// Vehicle info perk from the vehicle's free waiting minutes at airport pickups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute of free wait time at airports} other{{count} minutes of free wait time at airports}}'**
  String kAirportFreeWaitMinutes(num count);

  /// Vehicle info perk, shown when the vehicle's perks say allInclusiveRates.
  ///
  /// In en, this message translates to:
  /// **'All-inclusive rates'**
  String get kAllInclusiveRates;

  /// Vehicle info perk, shown when the vehicle's perks say hasWifi.
  ///
  /// In en, this message translates to:
  /// **'Free Internet'**
  String get kFreeInternet;

  /// Vehicle info perk, shown when the vehicle's perks say professionalChauffeur.
  ///
  /// In en, this message translates to:
  /// **'Professional Chauffeur'**
  String get kProfessionalChauffeur;

  /// Vehicle info perk when meet and greet is free.
  ///
  /// In en, this message translates to:
  /// **'Free meet and greet'**
  String get kFreeMeetAndGreet;

  /// Vehicle info perk with the meet and greet price, e.g. "Meet and greet for $15.00".
  ///
  /// In en, this message translates to:
  /// **'Meet and greet for {amount}'**
  String kMeetAndGreetFor(String amount);

  /// Vehicle info perk, e.g. "Free cancellation up until 1 hour 30 minutes before pickup".
  ///
  /// In en, this message translates to:
  /// **'Free cancellation up until {time} before pickup'**
  String kFreeCancellationBefore(String time);

  /// A duration in minutes, e.g. "30 minutes".
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String kMinutesCount(num count);

  /// A duration in hours and minutes, e.g. "1 hour 30 minutes" (both parts already worded).
  ///
  /// In en, this message translates to:
  /// **'{hours} {minutes}'**
  String kHoursAndMinutes(String hours, String minutes);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
