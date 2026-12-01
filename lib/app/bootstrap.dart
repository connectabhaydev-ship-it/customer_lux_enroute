import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import '../config/env/env.dart';
import '../core/global/observer/bloc_observer.dart';
import '../injection_container.dart';
import 'app.dart';

/// Shared startup for every flavor. Entry points (`main_<flavor>.dart`) only
/// call this; put Firebase, DI and other init here, never in an entry point.
Future<void> bootstrap(AppEnvironment environment, EnvValues values) async {
  WidgetsFlutterBinding.ensureInitialized();
  _ensureNativeFlavorMatches(environment);
  EnvironmentConfig.initialize(environment: environment, values: values);
  if (kDebugMode) debugPrint('App flavor: ${environment.name}');

  Bloc.observer = AppBlocObserver();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb
        ? HydratedStorageDirectory.web
        : HydratedStorageDirectory((await getApplicationDocumentsDirectory()).path),
  );

  // TODO(firebase): Firebase.initializeApp + NotificationService().init()
  // once `flutterfire configure` has been run per flavor.

  await ServiceLocator().setup();

  runApp(const App());
}

void _ensureNativeFlavorMatches(AppEnvironment environment) {
  final nativeFlavor = appFlavor;
  if (nativeFlavor == null || nativeFlavor == environment.name) return;
  throw StateError(
    'Native flavor "$nativeFlavor" was built with the ${environment.name} '
    'entry point. Run with --flavor ${environment.name} '
    '-t lib/main_${environment.name}.dart or switch both together.',
  );
}
