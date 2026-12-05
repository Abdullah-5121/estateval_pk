# Login with a database and Google sign-in - template (next branch)

Today login is a local demo: one account stored on the device (`AppState.signUp / logIn / logOut`).
This page is the plan for the next branch, `feature/firebase-auth`. Nothing here is wired into the app yet.

## Decide first
| Question | Suggested answer |
|----------|------------------|
| Auth provider | Firebase Authentication (email + password, Google) |
| Database for saved items / history | Cloud Firestore (optional; local storage keeps working without it) |
| Who owns the Firebase project | Abdullah; add Hassam and Fawad as members in the Firebase console |

## Steps
1. **Firebase console**: create a project, add an Android app with package name `pk.estateval.estateval_pk`
   (check `android/app/build.gradle` -> `applicationId`), download `google-services.json` into `android/app/`.
2. **Sign-in methods**: enable Email/Password and Google under Authentication.
3. **SHA-1 key (needed for Google sign-in)**: in `android/` run `./gradlew signingReport` (Windows: `gradlew signingReport`),
   copy the debug SHA-1 into Firebase -> Project settings -> your Android app. Every teammate who runs the app
   from their own PC has a different debug key: add each person's SHA-1.
4. **FlutterFire**: `dart pub global activate flutterfire_cli`, then `flutterfire configure`.
5. **Packages** (`pubspec.yaml`): `firebase_core`, `firebase_auth`, `google_sign_in` (use `^6.2.1`; v7 has a different API), optionally `cloud_firestore`.
6. **Code**: copy `docs/templates/firebase_auth_service.dart.txt` to `lib/services/auth_service.dart`, call
   `Firebase.initializeApp()` in `main()` and let `AppState` use an `AuthService` instead of the local account.
7. **Screens**: Login and Signup keep their layout; add a "Continue with Google" button that calls `signInWithGoogle()`.
8. **Tests**: keep `LocalAuthService` for unit tests so `flutter test` does not need Firebase.

## Things to agree on in the team
- `google-services.json` is listed in `.gitignore`. Either share it privately (chat / drive) or remove that line and commit it
  (it contains no secret keys, but it does identify your Firebase project). Decide once.
- Do not put passwords in Firestore. Firebase Auth stores them; the app keeps only the uid, name and email.
- Keep the old local login as a fallback until the Firebase one is tested on a phone.

## Suggested weekly split
| Part | Owner |
|------|-------|
| Firebase project, `google-services.json`, SHA-1 keys, packages | Abdullah |
| `AuthService` + `AppState` changes, tests | Hassam |
| Login / Signup screen changes, Google button, error messages | Fawad |
