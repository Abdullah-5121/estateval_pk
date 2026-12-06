# Firebase login + database (Week 10)

What the code does:

- **Email / password** and **Google** sign-in through Firebase Authentication
  (`lib/services/firebase_auth_service.dart`), forgot-password sends a reset email.
- **Cloud Firestore** keeps one document per user, `users/{uid}`: `name`, `email`, `savedListings`, `history`
  (`lib/services/firestore_cloud_store.dart`). It syncs after login and after every change; on a new phone
  you log in and your saved items and history come back (merged by id with anything already on the device).
- If Firebase is **not** set up on a machine, `Firebase.initializeApp()` fails safely and the app keeps the old
  local demo login. So `main` never breaks for a teammate who has not done the setup.
- `AppState` talks only to the `AuthService` / `CloudStore` interfaces, so `flutter test` uses fakes and needs no Firebase.

## One-time setup (Abdullah, project owner)

1. https://console.firebase.google.com -> **Add project** (`estateval-pk`). Analytics can stay off.
2. **Add app -> Android**. Package name must equal `applicationId` in `android/app/build.gradle.kts`
   (created by `flutter create --org pk.estateval`, so it is `pk.estateval.estateval_pk`; check the file).
3. Add the **debug SHA-1** (needed for Google sign-in): in the `android` folder run
   `gradlew signingReport` (Windows: `.\gradlew signingReport`), copy the `SHA1` under `Variant: debug`,
   paste it in Firebase -> Project settings -> Your apps -> Add fingerprint.
4. Download **google-services.json** and put it at `android/app/google-services.json`.
5. **Gradle** (the console shows the exact plugin version - use that one, it is `4.4.x` at the time of writing):
   - `android/settings.gradle.kts`, in the `plugins { ... }` block add
     `id("com.google.gms.google-services") version "4.4.4" apply false`
   - `android/app/build.gradle.kts`, in the `plugins { ... }` block add `id("com.google.gms.google-services")`
   - the packages need `minSdk = 24`: in `android/app/build.gradle.kts` set `minSdk = 24`
     (replace `flutter.minSdkVersion`).
6. **Authentication -> Sign-in method**: enable **Email/Password** and **Google** (pick a support email).
7. **Firestore Database -> Create database** (production mode, a region near you), then **Rules** tab:
   paste the contents of `firestore.rules` and **Publish**.
8. `flutter pub get`, then `flutter run`. Sign up with an email -> Firebase console -> Authentication -> Users
   shows it; Firestore -> `users` shows the document.

`google-services.json` is committed on purpose (it has no secret keys, it only identifies the project),
so teammates do not download it again.

## Every teammate (Hassam, Fawad)

1. Pull `main`. Do steps 3 and 5 (their own SHA-1 into the Firebase console; Gradle edits come with the pull
   if Abdullah committed them).
2. Abdullah: Firebase console -> Project settings -> Users and permissions -> add their Google accounts.
3. `flutter pub get` and `flutter run`.

## Google sign-in troubleshooting

| Symptom | Fix |
|---------|-----|
| Google button: "cancelled or failed" instantly | SHA-1 missing/wrong in Firebase, or `google-services.json` downloaded before adding it - add the SHA-1, download the file again |
| Error mentioning `serverClientId` | Firebase -> Authentication -> Google provider -> copy the **Web client ID**, run `flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<that id>` |
| "operation-not-allowed" | The sign-in method is not enabled (step 6) |
| Permission denied in the log | Rules not published (step 7) |
| App still uses local login | `google-services.json` or the Gradle plugin is missing; see the `Firebase is not available` line in the run log |

## Release APK

Add the **release** SHA-1 too (`signingReport` shows it once you have a release keystore), or Google sign-in
works in debug only.
