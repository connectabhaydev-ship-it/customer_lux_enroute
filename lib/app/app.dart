import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../config/env/environment_config.dart';
import '../core/design_system/design_system.dart';
import '../core/localization/l10n/app_localizations.dart';
import '../core/services/navigation_service/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: EnvironmentConfig.instance.appName,
      debugShowCheckedModeBanner: !EnvironmentConfig.instance.isProduction,
      theme: AppLightTheme.theme,
      darkTheme: AppDarkTheme.theme,
      routerConfig: router,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
