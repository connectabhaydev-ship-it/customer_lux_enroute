import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import 'app_environment.dart';
import 'env_values.dart';

/// Single source of runtime configuration. Read values only through
/// `EnvironmentConfig.instance` — never hard-code URLs or keys.
final class EnvironmentConfig {
  EnvironmentConfig._(this.environment, this.values);

  static EnvironmentConfig? _instance;

  static EnvironmentConfig get instance =>
      _instance ??
      (throw StateError(
        'EnvironmentConfig.initialize must run before the config is read.',
      ));

  static void initialize({
    required AppEnvironment environment,
    required EnvValues values,
  }) {
    _instance = EnvironmentConfig._(environment, values);
  }

  final AppEnvironment environment;
  final EnvValues values;

  bool get isProduction => environment.isProduction;

  /// Whether the phone field's country picker is enabled. Production is
  /// locked to the default country (United States).
  bool get canChangePhoneCountry => !isProduction;

  /// Test login prefilled on Login (`AppConstants.debugEmail` / `debugPassword`).
  /// Empty outside debug builds and in production.
  String get debugEmail => _debugOnly(AppConstants.debugEmail);
  String get debugPassword => _debugOnly(AppConstants.debugPassword);

  String _debugOnly(String value) => kDebugMode && !isProduction ? value : '';

  String get appName => values.appName;
  String get apiBaseUrl => values.apiBaseUrl;

  /// Numeric App Store ID (`APP_STORE_ID`) for the update prompt's store
  /// link on iOS; empty until the app is listed.
  String get appStoreId => values.appStoreId.trim();

  /// Support line (`SUPPORT_PHONE`, shown as written) riders call to book a pickup
  /// sooner than the booking window allows; empty = no Call button.
  String get supportPhone => values.supportPhone.trim();

  /// Google OAuth *web* client ID (`GOOGLE_SERVER_CLIENT_ID`): required by
  /// Google sign-in on Android (Credential Manager). Empty = sign-in off.
  String get googleServerClientId => values.googleServerClientId.trim();

  /// Google OAuth *iOS* client ID (`GOOGLE_IOS_CLIENT_ID`). Empty = iOS
  /// Google sign-in off.
  String get googleIosClientId => values.googleIosClientId.trim();

  /// Apple Services ID (`APPLE_SERVICE_ID`): Sign in with Apple on Android
  /// (web flow). iOS uses the native sheet and needs none.
  String get appleServiceId => values.appleServiceId.trim();

  /// Backend callback for Sign in with Apple on Android (`APPLE_REDIRECT_URI`).
  String get appleRedirectUri => values.appleRedirectUri.trim();

  /// Google Maps Platform key for the running platform
  /// (`GOOGLE_MAPS_API_KEY_ANDROID` / `_IOS`): used by the web APIs in
  /// `GoogleMapsService`. The native map SDKs read their own key from
  /// Gradle / Info.plist.
  String get googleMapsApiKey => defaultTargetPlatform == TargetPlatform.iOS
      ? values.googleMapsApiKeyIos
      : values.googleMapsApiKeyAndroid;

  /// Stripe publishable key (`pk_…`): tokenizes cards on the device before
  /// they are saved (`POST /api/card`).
  String get stripePublishableKey => values.stripePublishableKey;

  /// MQTT broker for realtime (ride tracking, chat) (`MQTT_HOST`); empty turns realtime off.
  String get mqttHost => values.mqttHost.trim();

  /// `MQTT_PORT`; 1883 when empty or invalid.
  int get mqttPort => int.tryParse(values.mqttPort.trim()) ?? _defaultMqttPort;

  /// `MQTT_USE_TLS`: `mqtts://` when `true`.
  bool get mqttUseTls => values.mqttUseTls.trim().toLowerCase() == 'true';

  /// The broker login shared by every client (`MQTT_USERNAME` /
  /// `MQTT_PASSWORD`); never logged.
  String get mqttUsername => values.mqttUsername;
  String get mqttPassword => values.mqttPassword;

  /// The server's `environment` (`MQTT_TOPIC_ENV`, e.g. `dev`): every topic
  /// starts with `lux/{env}/`; empty turns realtime off.
  String get mqttTopicEnv => values.mqttTopicEnv.trim();

  static const int _defaultMqttPort = 1883;
}
