import 'package:envied/envied.dart';

import 'env_keys.dart';
import 'env_values.dart';

part 'env_staging.g.dart';

@Envied(path: 'env/.env.staging', obfuscate: true)
final class EnvStaging implements EnvValues {
  const EnvStaging();

  @EnviedField(varName: EnvKeys.appName)
  static final String _appName = _EnvStaging._appName;

  @EnviedField(varName: EnvKeys.apiBaseUrl)
  static final String _apiBaseUrl = _EnvStaging._apiBaseUrl;

  @EnviedField(varName: EnvKeys.termsUrl)
  static final String _termsUrl = _EnvStaging._termsUrl;

  @EnviedField(varName: EnvKeys.privacyUrl)
  static final String _privacyUrl = _EnvStaging._privacyUrl;

  @EnviedField(varName: EnvKeys.muteApi)
  static final bool _muteApi = _EnvStaging._muteApi;

  @EnviedField(varName: EnvKeys.debugEmail)
  static final String _debugEmail = _EnvStaging._debugEmail;

  @EnviedField(varName: EnvKeys.debugPassword)
  static final String _debugPassword = _EnvStaging._debugPassword;

  @override
  String get appName => _appName;

  @override
  String get apiBaseUrl => _apiBaseUrl;

  @override
  String get termsUrl => _termsUrl;

  @override
  String get privacyUrl => _privacyUrl;

  @override
  bool get muteApi => _muteApi;

  @override
  String get debugEmail => _debugEmail;

  @override
  String get debugPassword => _debugPassword;
}
