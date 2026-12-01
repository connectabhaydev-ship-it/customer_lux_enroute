import 'package:customer_lux_enroute/app/bootstrap.dart';
import 'package:customer_lux_enroute/config/env/app_environment.dart';
import 'package:customer_lux_enroute/config/env/env_staging.dart';

Future<void> main() => bootstrap(AppEnvironment.staging, const EnvStaging());
