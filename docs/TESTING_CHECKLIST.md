# Manual testing checklist

Run on a real phone (clear the app data first for a clean run). Tick each line.

## First run
- [ ] Splash shows, then onboarding (3 slides, Skip and Next work)
- [ ] Sign up with empty / invalid fields shows errors; a valid sign-up opens the app
- [ ] Close and reopen: still logged in, no onboarding

## Home and listings
- [ ] City chips filter the list; search narrows results; empty search result shows a message
- [ ] Open a listing: images, specs, fair-price badge; Save heart toggles and persists

## Valuation
- [ ] Changing City switches Area to that city's first area; Plot disables bedrooms and bathrooms
- [ ] Marla / Kanal switch changes the size label
- [ ] Predicting screen leads to the Result screen
- [ ] Result shows price, range, price per marla vs area average; Save works
- [ ] Back to Valuate and run a second valuation

## History, Saved, Compare
- [ ] History lists both valuations, newest first; swipe deletes; Clear all asks to confirm
- [ ] Saved shows saved listings and saved valuations
- [ ] Compare two valuations side by side

## Insights, Profile, Settings
- [ ] Switch city in Insights: the charts update
- [ ] Settings: dark mode, default unit and price alerts persist after a restart
- [ ] Log out returns to Login; log in again works

## Model API (only if connected)
- [ ] With `API_BASE_URL` set, results show the model name and no "demo" note
- [ ] With the server stopped, the app still returns a demo estimate
