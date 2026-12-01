import 'package:customer_lux_enroute/config/env/env_values.dart';

/// Test double for [EnvValues]; use with `EnvironmentConfig.initialize`.
class FakeEnvValues implements EnvValues {
  const FakeEnvValues({
    this.appName = 'Lux Enroute Test',
    this.apiBaseUrl = 'https://test.invalid',
  });

  @override
  final String appName;

  @override
  final String apiBaseUrl;
}
