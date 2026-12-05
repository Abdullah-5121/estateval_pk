#!/usr/bin/env bash
# Builds the release APK. Extra arguments are passed to flutter build (e.g. --dart-define=API_BASE_URL=...)
set -e
flutter clean
flutter pub get
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter build apk --release "$@"
echo
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
