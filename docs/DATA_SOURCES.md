# Data sources and how the numbers were made

## Important: the data is synthetic
No real transaction dataset was available, so `server/data/synthetic_properties.csv` (6,080 rows) is **generated** by
`server/generate_dataset.py`. Each price is a transparent formula plus random noise:

```
price = rate_per_marla(area) x marla x type_factor x rooms_factor x size_factor x noise
```
- `type_factor`: House 1.0, Flat 0.75, Plot 0.5
- `rooms_factor`: 1 + 0.04 x (bedrooms - 3) + 0.02 x (bathrooms - 3) (plots have none)
- `size_factor`: (marla / 10) ^ -0.06, because bigger plots are slightly cheaper per marla
- `noise`: random +/-8% (log-normal)

A model trained on this data learns the formula. Its accuracy numbers (R2, error) therefore describe how well it
reproduces the generator, **not** how well it predicts real Pakistani prices. Use real listings or sale records
(for example scraped with permission, or provided by an agency) to retrain before relying on the output.

## Where the price levels come from
`rate_per_marla(area)` is chosen so that a **10 marla house with 4 bedrooms and 3 bathrooms** costs the average price
below. `basis` says how each level was obtained.

| City | Area | 10 marla house (PKR crore) | Basis |
|------|------|---------------------------:|-------|
| Lahore | DHA Phase 6 | 5.85 | Zameen index, Aug 2026 |
| Lahore | Gulberg III | 8.00 | estimate |
| Lahore | Bahria Town | 3.93 | Zameen index, Sep 2026 |
| Lahore | Johar Town | 4.58 | Zameen index, Sep 2026 |
| Lahore | Model Town | 5.41 | Zameen index, Aug 2026 |
| Islamabad | DHA Phase 2 | 6.97 | Zameen index, Aug 2026 |
| Islamabad | Bahria Town | 4.20 | estimate |
| Islamabad | F-10 | 14.00 | estimate |
| Islamabad | G-13 | 7.47 | Zameen index, Aug 2026 |
| Islamabad | E-11 | 9.50 | estimate |
| Karachi | DHA Phase 6 | 8.00 | derived from Dawn (Feb 2026) |
| Karachi | Clifton | 9.00 | derived from Dawn (Feb 2026) |
| Karachi | Gulshan-e-Iqbal | 4.00 | estimate |
| Karachi | North Nazimabad | 5.00 | derived from Dawn (Feb 2026) |
| Karachi | Bahria Town Karachi | 3.00 | estimate |
| Rawalpindi | Bahria Town | 4.35 | Zameen index, Sep 2026 |
| Rawalpindi | DHA Phase 1 | 6.00 | estimate |
| Rawalpindi | Satellite Town | 5.00 | estimate |
| Rawalpindi | Chaklala Scheme III | 4.82 | Zameen index, Sep 2026 |

Notes:
- Zameen figures are the averages shown on its 10-marla house price index pages, read in November 2026.
  The Islamabad Bahria Town page showed the same figure as the Lahore one, so it was treated as unreliable and estimated.
- Karachi figures come from the Dawn report on Karachi property prices (15 February 2026), which quotes bungalow
  prices per square yard; they were converted at 1 marla = 25.2 sq yd and rounded.
- "estimate" rows have no published figure. Treat them as plausible, not factual.
- Cross-check used: Zameen's average for a 10 marla **plot** in DHA Phase 6 Lahore is about PKR 2.73 crore; the model
  predicts about 2.8 crore for the same plot.

Sources: [Zameen DHA Phase 6 plot index](https://www.zameen.com/index/buy/plots/lahore/dha-defence/10-marla-dha-phase-6-plot-price-index.html),
[Zameen DHA Phase 6 houses](https://www.zameen.com/index/buy/houses/lahore/dha-defence/dha-phase-6-1448/10-marla),
[Zameen Johar Town](https://www.zameen.com/ur/index/buy/houses/lahore/johar-town/10-marla-johar-town-house-price-index.html),
[Zameen Bahria Town Lahore](https://www.zameen.com/index/buy/houses/lahore/bahria-town/10-marla-bahria-town-house-price-index.html),
[Zameen Model Town](https://www.zameen.com/index/buy/houses/lahore/model-town-8/10-marla/),
[Zameen G-13](https://www.zameen.com/index/buy/houses/islamabad/g-13-330/10-marla/),
[Zameen DHA Phase 2 Islamabad](https://www.zameen.com/index/buy/houses/islamabad/dha-defence-phase-2-339/10-marla/),
[Zameen Bahria Town Rawalpindi](https://www.zameen.com/ur/index/buy/houses/rawalpindi/bahria-town-rawalpindi/10-marla-bahria-town-rawalpindi-house-price-index.html),
[Zameen Chaklala Scheme](https://www.zameen.com/ur/index/buy/houses/rawalpindi/chaklala-scheme/10-marla-chaklala-scheme-house-price-index.html),
[Dawn, Karachi property](https://www.dawn.com/news/1973318).

## One source of truth
Edit the `AREAS` table in `server/generate_dataset.py`, then run:
```bash
cd server
python generate_dataset.py --write-dart ../lib/data/constants.dart
python train_model.py
```
This rewrites the CSV and `lib/data/constants.dart` together, so the training data, the demo estimator and the
Insights screen always agree.

## What else is illustrative
- The sample listings (`lib/data/sample_listings.dart`) are priced around the fair estimate on purpose:
  four fair, two below market and two above market, so every badge can be seen. `test/fair_price_test.dart` checks it.
- The monthly trend lines on the Insights screen are an illustrative series built from the area rates, not market history.
