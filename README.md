# EstateVal PK

Pakistan real-estate valuation app built with Flutter. Pick a city, area, property type, size and rooms,
and get an estimated fair price in PKR for Lahore, Islamabad, Karachi and Rawalpindi. Browse listings with a
"fair price" badge, save properties, keep a valuation history, compare two properties and view market insights.

> University project (Mobile Application Development), built by a team of three, one reviewed pull request per week.
> The estimator is a **placeholder** until a trained model is connected through the model API (see
> [docs/MODEL_INTEGRATION.md](docs/MODEL_INTEGRATION.md)). Listings and area rates are sample data.

## Features
- Splash, onboarding, local sign-up / log-in (demo auth stored on the device)
- Home with search, city chips, featured listings and Property Detail with a fair-price badge
- Valuation flow: form (city, area, type, bedrooms, bathrooms, size in Marla/Kanal), loading screen and result with a confidence range and price per Marla vs area average
- History, Saved items and a side-by-side Compare screen
- Insights: city price trends and top areas
- Profile and Settings: dark mode, default area unit, price-alert toggle, log out
- Clean model hook (`PricePredictor`) with a remote API client and automatic fallback

## Weekly progress

| Week | Branch | Scope | Status |
|------|--------|-------|--------|
| 1 | `feature/setup-design-system` | Project setup, theme, formatters, shared widgets | Done |
| 2 | `feature/auth-onboarding` | Splash, onboarding, login, signup, app state | Done |
| 3 | `feature/home-listings` | Bottom nav, Home, listings, Property Detail | Done |
| 4 | `feature/valuation-flow` | Valuation form, predicting, result, model interface | Done |
| 5 | `feature/history-saved-compare` | History, Saved, Compare | Done |
| 6 | `feature/insights-profile-settings` | Insights, Profile, Settings, dark mode | Done |
| 7 | `feature/ml-integration` | Model API client, server template | Done |
| 8 | `release/*` | Tests, docs, release build | Done |

## Run it
1. Install Flutter (3.22+ recommended) and run `flutter doctor` until the Android toolchain is green.
2. `git clone https://github.com/Abdullah-5121/estateval_pk.git` and open a terminal in the folder.
3. `flutter pub get`
4. Plug in a phone (USB debugging on) or start an emulator, then `flutter run`.
5. Tests: `flutter test`
6. Release APK: see [docs/RELEASE.md](docs/RELEASE.md).

If the `android/` or `ios/` folders are ever missing, run `setup.bat` (Windows) or `./setup.sh` first.

## Connect the model (optional)
```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```
Without it the app uses the demo estimator and labels results as demo estimates.
Train and run the API from `server/` (see `server/README.md`).

## Project structure
```
lib/
  main.dart                      entry point: provider + theme + predictor
  config/      app_config.dart   build-time API address
  core/        theme.dart, format.dart
  data/        constants.dart (cities, areas, placeholder rates), sample_listings.dart
  models/      property.dart, valuation.dart
  services/    predictor_service.dart (interface + demo), remote_predictor.dart, predictor_factory.dart
  state/       app_state.dart    auth, settings, saved items, history (shared_preferences)
  widgets/     common.dart, property_widgets.dart
  screens/     splash, onboarding, login, signup, main_shell (bottom nav), home,
               property_detail, valuation_form, predicting, result, history, saved,
               compare, insights, profile, settings
server/        FastAPI model API + training script
test/          unit tests (formatters, validators, models, predictor, app state)
docs/          plan, git guide, architecture, model integration, release, testing checklist
```
More detail: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Team and workflow
Abdullah (repository owner), Hassam and Fawad. `main` is only changed through reviewed pull requests; see
[docs/GIT_GUIDE.md](docs/GIT_GUIDE.md) and [docs/PROJECT_PLAN.md](docs/PROJECT_PLAN.md).

## Known limitations
- Login is a local demo (one account per device); real authentication is future work.
- Listings, area rates and the Insights charts are sample data.
- Estimates are indicative and not a formal valuation.
