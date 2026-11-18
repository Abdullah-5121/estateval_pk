const kCities = ['Lahore', 'Islamabad', 'Karachi', 'Rawalpindi'];
const kPropertyTypes = ['House', 'Flat', 'Plot'];
const kTypeFactor = {'House': 1.0, 'Flat': 0.7, 'Plot': 0.55};

/// PLACEHOLDER market rates (PKR per marla). Illustrative numbers only -
/// used by the demo estimator and the Insights screen until the real
/// model / dataset is connected. Do NOT treat these as real market data.
const Map<String, Map<String, double>> kAreaRate = {
  'Lahore': {
    'DHA Phase 6': 3800000,
    'Gulberg III': 4200000,
    'Bahria Town': 1900000,
    'Johar Town': 2600000,
    'Model Town': 3400000,
  },
  'Islamabad': {
    'DHA Phase 2': 3200000,
    'Bahria Town': 1800000,
    'F-10': 6000000,
    'G-13': 2200000,
    'E-11': 4500000,
  },
  'Karachi': {
    'DHA Phase 6': 4500000,
    'Clifton': 5500000,
    'Gulshan-e-Iqbal': 2400000,
    'North Nazimabad': 2200000,
    'Bahria Town Karachi': 1200000,
  },
  'Rawalpindi': {
    'Bahria Town': 1700000,
    'DHA Phase 1': 2000000,
    'Satellite Town': 2100000,
    'Chaklala Scheme III': 1900000,
  },
};

final Map<String, List<String>> kAreas = {
  for (final e in kAreaRate.entries) e.key: e.value.keys.toList(),
};
