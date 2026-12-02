import 'package:customer_lux_enroute/config/env/env_values.dart';

/// Test double for [EnvValues]; use with `EnvironmentConfig.initialize`.
class FakeEnvValues implements EnvValues {
  const FakeEnvValues({
    this.appName = 'Lux Enroute Test',
    this.apiBaseUrl = 'https://test.invalid',
    this.termsUrl = 'https://test.invalid/terms',
    this.privacyUrl = 'https://test.invalid/privacy',
    this.muteApi = false,
    this.debugEmail = '',
    this.debugPassword = '',
    this.googleMapsApiKeyAndroid = '',
    this.googleMapsApiKeyIos = '',
  });

  @override
  final String appName;

  @override
  final String apiBaseUrl;

  @override
  final String termsUrl;

  @override
  final String privacyUrl;

  @override
  final bool muteApi;

  @override
  final String debugEmail;

  @override
  final String debugPassword;

  @override
  final String googleMapsApiKeyAndroid;

  @override
  final String googleMapsApiKeyIos;
}
