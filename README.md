# Social Feed (Mobile Web)

A mobile-web-only social media app with passwordless sign-in, posts (title/content/link), upvotes/downvotes, and one comment per user per post.

## Features

- **Passwordless sign-in** via Firebase email link
- **Posts** with optional title, content, and link (at least one required)
- **Link validation** — rejects invalid or unsafe URLs (javascript:, data:, etc.)
- **Upvotes/downvotes** stored as lists of user IDs
- **Comments** — one per user per post, keyed by `userId`
- **Routes**: `/` (feed), `/sign-in`, `/create`, `/posts/:id`
- **Configurable labels** — all user-facing text in `lib/core/config/app_strings.dart`

## Setup

1. **Firebase Console**
   - Enable **Email/Password** and **Email link (passwordless sign-in)** in Auth → Sign-in method
   - Add your domain (and `localhost` for dev) to **Authorized domains**
   - Deploy Firestore rules: `firebase deploy --only firestore`

2. **Run**
   ```bash
   flutter pub get
   flutter run -d chrome
   ```

3. **Change user-facing text**  
   Edit `lib/core/config/app_strings.dart` to update labels, buttons, and messages.

## Project structure

```
lib/
  core/
    config/app_strings.dart     # All user-facing strings
    constants/route_paths.dart
    routing/
    services/link_validator.dart
  features/
    auth/
    posts/
      models/
      screens/
```
