import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:toastification/toastification.dart';

import '../config/env/environment_config.dart';
import '../core/design_system/design_system.dart';
import '../core/global/global.dart';
import '../core/localization/localization.dart';
import '../core/services/navigation_service/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => LocaleCubit()),
      ],
      child: ToastificationWrapper(
        child: Builder(
          builder: (context) {
            final themeMode = context.watch<ThemeCubit>().state;
            final locale = context.select(
              (LocaleCubit c) => c.state.currentLocale,
            );
            return MaterialApp.router(
              title: EnvironmentConfig.instance.appName,
              debugShowCheckedModeBanner:
                  !EnvironmentConfig.instance.isProduction,
              theme: AppLightTheme.theme,
              darkTheme:
                  AppDarkTheme.theme, // null until a dark palette is designed
              themeMode: themeMode,
              locale: locale,
              supportedLocales: AppLocale.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
