import 'package:customer_lux_enroute/config/env/env_values.dart';

/// Test double for [EnvValues]; use with `EnvironmentConfig.initialize`.
class FakeEnvValues implements EnvValues {
  const FakeEnvValues({
    this.appName = 'Lux Enroute Test',
    this.apiBaseUrl = 'https://test.invalid',
    this.googleMapsApiKeyAndroid = '',
    this.googleMapsApiKeyIos = '',
    this.stripePublishableKey = '',
    this.mqttHost = '',
    this.mqttPort = '',
    this.mqttUseTls = '',
    this.mqttUsername = '',
    this.mqttPassword = '',
    this.mqttTopicEnv = '',
    this.appStoreId = '',
    this.supportPhone = '',
    this.googleServerClientId = '',
    this.googleIosClientId = '',
    this.appleServiceId = '',
    this.appleRedirectUri = '',
  });

  @override
  final String appName;

  @override
  final String apiBaseUrl;

  @override
  final String googleMapsApiKeyAndroid;

  @override
  final String googleMapsApiKeyIos;

  @override
  final String stripePublishableKey;

  @override
  final String mqttHost;

  @override
  final String mqttPort;

  @override
  final String mqttUseTls;

  @override
  final String mqttUsername;

  @override
  final String mqttPassword;

  @override
  final String mqttTopicEnv;

  @override
  final String appStoreId;

  @override
  final String supportPhone;

  @override
  final String googleServerClientId;

  @override
  final String googleIosClientId;

  @override
  final String appleServiceId;

  @override
  final String appleRedirectUri;
}
