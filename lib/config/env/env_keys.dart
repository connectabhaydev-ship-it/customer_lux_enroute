import 'package:meta/meta.dart';

/// Variable names used in `env/.env.<flavor>`.
@immutable
abstract final class EnvKeys {
  const EnvKeys._();

  static const appName = 'APP_NAME';
  static const apiBaseUrl = 'API_BASE_URL';
  static const debugEmail = 'DEBUG_EMAIL';
  static const debugPassword = 'DEBUG_PASSWORD';
  static const googleMapsApiKeyAndroid = 'GOOGLE_MAPS_API_KEY_ANDROID';
  static const googleMapsApiKeyIos = 'GOOGLE_MAPS_API_KEY_IOS';
  static const stripePublishableKey = 'STRIPE_PUBLISHABLE_KEY';
  static const mqttHost = 'MQTT_HOST';
  static const mqttPort = 'MQTT_PORT';
  static const mqttUseTls = 'MQTT_USE_TLS';
  static const mqttUsername = 'MQTT_USERNAME';
  static const mqttPassword = 'MQTT_PASSWORD';
  static const mqttTopicEnv = 'MQTT_TOPIC_ENV';
  static const appStoreId = 'APP_STORE_ID';
  static const googleServerClientId = 'GOOGLE_SERVER_CLIENT_ID';
  static const googleIosClientId = 'GOOGLE_IOS_CLIENT_ID';
  static const appleServiceId = 'APPLE_SERVICE_ID';
  static const appleRedirectUri = 'APPLE_REDIRECT_URI';
}
