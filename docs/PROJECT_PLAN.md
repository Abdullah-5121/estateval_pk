# EstateVal PK - 8 week plan

Each week = one branch = one pull request into `main`. `main` always runs.

Two files in the full app depend on others, so a few things moved slightly from the first draft:
`AppState` needs the models and the `PricePredictor` interface, so those arrive in Week 2 with it
(the valuation *screens* still come in Week 4). Login jumps to `MainShell`, so Week 2 ships a tiny
placeholder `MainShell` that Week 3 replaces with the real bottom navigation.

| Week | Branch | Files added / changed | How to test |
|------|--------|-----------------------|-------------|
| 1 | `feature/setup-design-system` | `pubspec.yaml`, `main.dart`, `core/theme.dart`, `core/format.dart`, `data/constants.dart`, `widgets/common.dart`, `screens/design_demo_screen.dart`, 2 test files | Demo screen: buttons, fields, pickers, dark toggle; `flutter test` |
| 2 | `feature/auth-onboarding` | `models/property.dart`, `models/valuation.dart`, `services/predictor_service.dart`, `state/app_state.dart`, `splash_screen`, `onboarding_screen`, `login_screen`, `signup_screen`, placeholder `main_shell`; pubspec adds `provider`, `shared_preferences`; `main.dart` uses `AppState`; demo screen removed | Splash -> onboarding -> sign up -> log in -> restart app, still logged in |
| 3 | `feature/home-listings` | real `main_shell` (bottom nav), `data/sample_listings.dart`, `home_screen`, `property_detail_screen`, `widgets/property_widgets.dart` (ListingImage, VerdictBadge, PropertyCard) | Search, city chips, open a listing, save it |
| 4 | `feature/valuation-flow` | `valuation_form_screen`, `predicting_screen`, `result_screen`, `ValuationTile` | Run a valuation end to end |
| 5 | `feature/history-saved-compare` | `history_screen`, `saved_screen`, `compare_screen` | Two valuations, compare, swipe to delete |
| 6 | `feature/insights-profile-settings` | `insights_screen`, `profile_screen`, `settings_screen`, dark mode saved in settings | Switch city, dark mode, log out |
| 7 | `feature/ml-integration` | Real `PricePredictor` implementation, real data, `docs/MODEL_INTEGRATION.md` | Compare estimates against your dataset |
| 8 | `release/final` | Bug fixes, more tests, README polish, screenshots, release APK | Full run on the phone |

## Hand-offs between weeks (checked by simulating each week's file set)

Some screens in the full app reference screens from later weeks. To keep every week compiling,
each week ships a small stub that the later week replaces:

| Week | Stub / adjustment | Replaced in |
|------|-------------------|-------------|
| 2 | `main_shell.dart` is a placeholder page after login | Week 3 |
| 3 | Bottom nav: Valuate, Insights and Profile tabs show "coming soon" pages | Weeks 4 and 6 |
| 3 | Screens import `widgets/property_widgets.dart` (ListingImage, PropertyCard, VerdictBadge) | - |
| 4 | Result screen's Compare button shows a "coming next week" message | Week 5 |
| 5 | `ValuationTile` is added to `property_widgets.dart` for History | - |

Rule for every week: run `flutter analyze` and `flutter test` before the first commit.

## Week 1 definition of done

- [ ] `flutter pub get` and `flutter run` work on a clean clone
- [ ] Demo screen shows all shared widgets in light and dark mode
- [ ] `flutter test` passes
- [ ] README explains how to run the project
- [ ] PR opened from `feature/setup-design-system` into `main` and merged
