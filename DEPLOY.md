# Multi-App Deployment Guide

Deploy the custom landing page plus three Flutter web apps on Firebase Hosting.

## Structure

```
/
├── index.html          ← Custom landing (HTML/CSS) with 3 app links
├── feed/               ← This app (Social Feed, has routing)
├── app2/               ← Your second app (has routing)
└── app3/               ← Your third app (single page)
```

## Step 1: Create the deploy folder and landing page

The `deploy/` folder and `deploy/index.html` are already set up. Edit `deploy/index.html` to change the app names and hrefs:

- `/feed/` → This app (Social Feed)
- `/app2/` → Second app (rename the link text as needed)
- `/app3/` → Third app (rename the link text as needed)

## Step 2: Build this app (Social Feed)

From the project root:

```bash
flutter build web \
  --base-href /feed/ \
  --dart-define=FLUTTER_WEB_BASE_PATH=/feed
```

Copy the output into deploy:

```bash
mkdir -p deploy
rm -rf deploy/feed
cp -r build/web deploy/feed
```

Or use the script:

```bash
chmod +x scripts/build_and_prepare_deploy.sh
./scripts/build_and_prepare_deploy.sh
```

## Step 3: Build App 2 (with routing)

In your second project directory:

```bash
flutter build web \
  --base-href /bronze/age/collapse/ \
  --dart-define=FLUTTER_WEB_BASE_PATH=/bronze/age/collapse
```

Your App 2 must use `FLUTTER_WEB_BASE_PATH` in its route paths (like this app does). If it uses GoRouter, add a base path:

```dart
static final String _base = const String.fromEnvironment(
  'FLUTTER_WEB_BASE_PATH',
  defaultValue: '/',
);
// Use _base when defining route paths
```

Copy to deploy:

```bash
cp -r build/web ../sam_dev/location_information/deploy/bronze/age/collapse
```

## Step 4: Build App 3 (single page)

In your third project directory:

```bash
flutter build web --base-href /app3/
```

No routing base path is needed. Copy to deploy:

```bash
cp -r build/web /path/to/location_information/deploy/app3
```

## Step 5: Deploy

From the `location_information` project root:

```bash
firebase deploy --only hosting
```

## firebase.json

Hosting is configured to serve from `deploy/` with rewrites for client-side routing:

- `/` → `deploy/index.html` (landing page)
- `/feed` and `/feed/**` → `deploy/feed/index.html`
- `/app2` and `/app2/**` → `deploy/app2/index.html`
- `/app3` and `/app3/**` → `deploy/app3/index.html`

## Customizing paths

To use different paths (e.g. `/dashboard/` instead of `/app2/`):

1. Update `firebase.json` rewrites
2. Update `deploy/index.html` links
3. Rebuild the app with the new `--base-href` and `--dart-define=FLUTTER_WEB_BASE_PATH`

## Authorized domains (Firebase Auth)

If using Firebase Auth (e.g. email links), add your hosting domain to **Authentication → Settings → Authorized domains** in the Firebase console.
