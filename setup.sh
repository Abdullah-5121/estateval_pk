#!/usr/bin/env bash
# Generates the android/ios platform folders around the Dart code, then installs packages.
set -e
flutter create . --project-name estateval_pk --org pk.estateval --platforms=android,ios
# flutter create adds a default counter-app test that does not match this app.
rm -f test/widget_test.dart
flutter pub get
echo "Done. Add the INTERNET permission (see README step 4), then run: flutter run"
