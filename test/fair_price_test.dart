import 'package:estateval_pk/data/constants.dart';
import 'package:estateval_pk/data/sample_listings.dart';
import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/services/predictor_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('area rates are in a plausible range (PKR per marla)', () {
    for (final city in kAreaRate.entries) {
      for (final area in city.value.entries) {
        expect(area.value, inInclusiveRange(2000000, 15000000), reason: '${city.key} ${area.key}');
      }
    }
  });

  test('sample listings are priced around the fair estimate', () async {
    // l1, l4, l6, l8 fair | l2, l7 below market | l3, l5 above market
    const expected = {
      'l1': PriceVerdict.fair,
      'l2': PriceVerdict.below,
      'l3': PriceVerdict.above,
      'l4': PriceVerdict.fair,
      'l5': PriceVerdict.above,
      'l6': PriceVerdict.fair,
      'l7': PriceVerdict.below,
      'l8': PriceVerdict.fair,
    };
    final predictor = MockPricePredictor();
    for (final l in kListings) {
      final est = await predictor.predict(l.toInput());
      expect(verdictFor(l.price, est.price), expected[l.id], reason: '${l.id} ${l.title} ${l.area}');
    }
  });

  test('a listing is never a borderline call (more than 4 points from the 7% limit)', () async {
    final predictor = MockPricePredictor();
    for (final l in kListings) {
      final est = await predictor.predict(l.toInput());
      final d = ((l.price - est.price) / est.price).abs();
      expect((d - 0.07).abs(), greaterThan(0.04), reason: l.id);
    }
  });
}
