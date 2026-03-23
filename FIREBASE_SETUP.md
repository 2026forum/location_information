# Firebase Setup

This app uses Firebase (Auth, Firestore). Configure your own Firebase project before running.

## 1. Create a Firebase project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a project (or use an existing one)
3. Enable **Authentication** → Email/Password (or Email link)
4. Create a **Firestore Database**
5. Register a **Web app** to get your config

## 2. Generate config with FlutterFire CLI

```bash
dart run flutterfire configure
```

This creates `lib/firebase_options.dart` with your project credentials. That file is gitignored.

## 3. Copy Firebase config (if not using FlutterFire)

If you prefer to set up manually:

1. Copy `firebase.json.example` to `firebase.json`
2. Create `lib/firebase_options.dart` with your Firebase Web app config:

```dart
// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => web;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT_ID.firebasestorage.app',
  );
}
```

Get these values from Firebase Console → Project Settings → Your apps.

## 4. Deploy Firestore rules (optional)

```bash
firebase deploy --only firestore:rules
```

Rules are in `firestore.rules`.
