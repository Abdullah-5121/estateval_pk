# Building the release APK

## One-time Android setup
1. **Internet permission** (needed for Google Fonts and the model API).
   In `android/app/src/main/AndroidManifest.xml`, inside `<manifest>` and above `<application>`, add:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
2. **App name on the phone.** In the same file, change `android:label="estateval_pk"` to `android:label="EstateVal PK"`.
3. The build is signed with the debug key by default, which is fine for a university demo.
   Publishing on the Play Store would need your own keystore (`android/key.properties`, never committed).

## Build
Windows: `tool\build_apk.bat`   macOS/Linux: `./tool/build_apk.sh`

Both run `flutter clean`, `flutter pub get`, `flutter analyze`, `flutter test` and then `flutter build apk --release`.
To connect the model, pass the address through:
```bash
tool\build_apk.bat --dart-define=API_BASE_URL=https://your-api.example.com
```
Output: `build/app/outputs/flutter-apk/app-release.apk`. Copy it to a phone and install it.
A smaller APK per CPU type: `flutter build apk --release --split-per-abi`.

## If the build fails
- `Gradle` / `JDK` errors: run `flutter doctor -v` and fix what it marks in red.
- Network errors during the first build are normal; Gradle downloads dependencies. Retry on a stable connection.
- Fonts missing at runtime in release: the INTERNET permission (step 1) is missing.
