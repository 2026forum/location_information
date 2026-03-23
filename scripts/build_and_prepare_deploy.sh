#!/bin/bash
# Build this app (Social Feed) and prepare the deploy folder.
# Run from project root: ./scripts/build_and_prepare_deploy.sh
set -e

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"

echo "Building Social Feed for /feed/..."
flutter build web \
  --base-href /feed/ \
  --dart-define=FLUTTER_WEB_BASE_PATH=/feed

echo "Preparing deploy folder..."
mkdir -p deploy
if [ ! -f deploy/index.html ]; then
  echo "Error: deploy/index.html not found. Create it first (see DEPLOY.md)."
  exit 1
fi

# Copy this app's build to deploy/feed
rm -rf deploy/feed
cp -r build/web deploy/feed
echo "Done: deploy/feed/ is ready."
echo ""
echo "Next: Build and copy your other two apps:"
echo "  1. App 2 (with routing):"
echo "     cd /path/to/app2"
echo "     flutter build web --base-href /app2/ --dart-define=FLUTTER_WEB_BASE_PATH=/app2"
echo "     cp -r build/web $PROJECT_ROOT/deploy/app2"
echo ""
echo "  2. App 3 (single page):"
echo "     cd /path/to/app3"
echo "     flutter build web --base-href /app3/"
echo "     cp -r build/web $PROJECT_ROOT/deploy/app3"
echo ""
echo "Then deploy: firebase deploy --only hosting"
