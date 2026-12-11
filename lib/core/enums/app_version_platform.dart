/// The version API's `appType` for this (customer) app: one per store
/// listing. The API's driver values (`androidD` / `iosD`) belong to the
/// driver app.
enum AppVersionPlatform {
  android('android'),
  ios('ios');

  const AppVersionPlatform(this.apiKey);

  /// The `appType` value sent to `/api/version/check`.
  final String apiKey;

  /// The listing for iOS ([isIos]) or Android.
  static AppVersionPlatform of({required bool isIos}) =>
      isIos ? AppVersionPlatform.ios : AppVersionPlatform.android;
}
