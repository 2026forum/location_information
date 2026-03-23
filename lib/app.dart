import 'package:flutter/material.dart';

import 'core/config/app_strings.dart';
import 'core/routing/app_router.dart';
import 'core/services/theme_preferences_service.dart';

/// Root app widget. Mobile-web optimized.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemePreferencesService.instance,
      builder: (context, _) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: AppStrings.appTitle,
          routerConfig: AppRouter.createRouter(),
          theme: ThemePreferencesService.instance.themeData,
        );
      },
    );
  }
}
