import 'auth_url_stub.dart' if (dart.library.js_interop) 'auth_url_web.dart' as auth_url;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles passwordless email-link authentication via Firebase.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const String _emailKey = 'auth_email_for_link';
  static const String _displayNameKey = 'auth_display_name_for_link';
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;
  /// Display name from Firebase Auth, or null if not set.
  String? get currentUserDisplayName => _auth.currentUser?.displayName;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Persists email and optional displayName for same-device sign-in completion.
  Future<void> _persistForLink(String email, {String? displayName}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
    if (displayName != null && displayName.trim().isNotEmpty) {
      await prefs.setString(_displayNameKey, displayName.trim());
    } else {
      await prefs.remove(_displayNameKey);
    }
  }

  /// Retrieves persisted email.
  Future<String?> _getPersistedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  /// Retrieves persisted display name.
  Future<String?> _getPersistedDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_displayNameKey);
  }

  /// Clears persisted auth data after successful sign-in.
  Future<void> _clearPersistedAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_displayNameKey);
  }

  /// Returns the current full URL (for web). Used when completing sign-in from email link.
  String get _currentUrl => auth_url.currentUrl;

  /// Sends a sign-in link to [email]. Uses [baseUrl] for the redirect (must be authorized in Firebase).
  /// [displayName] is optional and applied after sign-in completes.
  Future<void> sendSignInLink({
    required String email,
    required String baseUrl,
    String? displayName,
  }) async {
    final actionCodeSettings = ActionCodeSettings(
      url: baseUrl,
      handleCodeInApp: true,
    );

    await _auth.sendSignInLinkToEmail(
      email: email.trim(),
      actionCodeSettings: actionCodeSettings,
    );
    await _persistForLink(email.trim(), displayName: displayName);
  }

  /// Completes sign-in when user opens the email link. Call on app init.
  /// Returns true if sign-in was completed from an email link.
  Future<bool> completeSignInFromLink() async {
    final link = _currentUrl;
    if (!_auth.isSignInWithEmailLink(link)) return false;

    final email = await _getPersistedEmail();
    if (email == null || email.isEmpty) return false;

    final userCredential = await _auth.signInWithEmailLink(email: email, emailLink: link);
    final displayName = await _getPersistedDisplayName();
    if (displayName != null && displayName.isNotEmpty && userCredential.user != null) {
      await userCredential.user!.updateProfile(displayName: displayName);
    }
    await _clearPersistedAuth();
    return true;
  }

  /// Signs in anonymously. Enable Anonymous provider in Firebase Console.
  /// [displayName] is optional and set on the user profile.
  Future<void> signInAnonymously({String? displayName}) async {
    final userCredential = await _auth.signInAnonymously();
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty && userCredential.user != null) {
      await userCredential.user!.updateProfile(displayName: name);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
