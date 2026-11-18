@echo off
flutter create . --project-name estateval_pk --org pk.estateval --platforms=android,ios
if exist test\widget_test.dart del test\widget_test.dart
flutter pub get
echo Done. Add the INTERNET permission (see README step 4), then run: flutter run
