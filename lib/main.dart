import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/theme_preferences_service.dart';
import 'features/auth/auth_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Load theme preferences before first frame
  await ThemePreferencesService.instance.load();

  // Complete sign-in if user opened app from email link
  await AuthService.instance.completeSignInFromLink();

  runApp(const App());
}
