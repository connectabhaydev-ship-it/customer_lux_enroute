import 'package:flutter/material.dart';

import '../../../../config/env/environment_config.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const String routeName = '/splash';

  @override
  Widget build(BuildContext context) {
    final config = EnvironmentConfig.instance;
    return Scaffold(
      body: Center(
        child: Text('${config.appName} (${config.environment.name})'),
      ),
    );
  }
}
