import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../features/auth/auth_service.dart';

/// Notifies GoRouter when auth state changes so redirect can re-run.
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier() {
    _subscription = AuthService.instance.authStateChanges.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
