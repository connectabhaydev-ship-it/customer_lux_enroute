import 'package:customer_lux_enroute/app/bootstrap.dart';
import 'package:customer_lux_enroute/config/env/app_environment.dart';
import 'package:customer_lux_enroute/config/env/env_development.dart';

Future<void> main() => bootstrap(AppEnvironment.development, const EnvDevelopment());
