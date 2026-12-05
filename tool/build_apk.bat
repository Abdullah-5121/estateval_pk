@echo off
rem Builds the release APK. Extra arguments are passed to flutter build (e.g. --dart-define=API_BASE_URL=...)
call flutter clean
call flutter pub get
call flutter analyze --no-fatal-infos --no-fatal-warnings
call flutter test
if errorlevel 1 (
  echo Tests failed - fix them before building.
  exit /b 1
)
call flutter build apk --release %*
echo.
echo APK: build\app\outputs\flutter-apk\app-release.apk
