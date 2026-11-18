# EstateVal PK

Pakistan real-estate valuation app built with Flutter. Pick a city, area, type, size and rooms,
and the app estimates a fair price in PKR (Lahore, Islamabad, Karachi, Rawalpindi).

> **Status: work in progress.** Built week by week - see the progress table below and
> [docs/PROJECT_PLAN.md](docs/PROJECT_PLAN.md).

## Progress

| Week | Branch | Scope | Status |
|------|--------|-------|--------|
| 1 | `feature/setup-design-system` | Project setup, theme, formatters, shared widgets | In progress |
| 2 | `feature/auth-onboarding` | Splash, onboarding, login, signup, app state | Planned |
| 3 | `feature/home-listings` | Bottom nav, Home, listings, Property Detail | Planned |
| 4 | `feature/valuation-flow` | Valuation form, predicting, result, model interface | Planned |
| 5 | `feature/history-saved-compare` | History, Saved, Compare | Planned |
| 6 | `feature/insights-profile-settings` | Insights, Profile, Settings, dark mode | Planned |
| 7 | `feature/ml-integration` | Real ML model + real data | Planned |
| 8 | `release/final` | Bug fixes, tests, docs, release APK | Planned |

## Run it

1. Install Flutter (3.22+ recommended) and run `flutter doctor` until the Android toolchain is green.
2. Open a terminal inside this folder.
3. Generate the platform folders and install packages:
   - Windows: `setup.bat`
   - macOS/Linux: `./setup.sh`

   (or manually: `flutter create . --project-name estateval_pk --org pk.estateval --platforms=android,ios`,
   delete `test/widget_test.dart`, then `flutter pub get`)
4. Release builds need internet for Google Fonts. In `android/app/src/main/AndroidManifest.xml`, inside
   `<manifest>` and above `<application>`, add:
   `<uses-permission android:name="android.permission.INTERNET"/>`
5. Start an emulator or plug in a phone (USB debugging on), then `flutter run`.
6. Run the tests with `flutter test`.

## Structure (Week 1)

```
lib/
  main.dart                       app entry, light/dark theme
  core/       theme.dart          Figma colours, text style helper, AppTheme
              format.dart         PKR formatting (Cr / L / K), dates, sizes
  data/       constants.dart      cities, areas, placeholder rates (sample data)
  widgets/    common.dart         shared UI: AppCard, PrimaryButton, AppTextField,
                                  PickerField, StepperField, PillChip, EmptyState, ...
  screens/    design_demo_screen  showcase of every shared widget
test/         format_test.dart, validators_test.dart
```

## What to check in Week 1

Run the app: you should see the "Design system" demo screen. Toggle dark mode (top right),
tap every button, open the City/Area pickers, fill the form and press "Validate form",
type an amount and watch the PKR formatting change.
