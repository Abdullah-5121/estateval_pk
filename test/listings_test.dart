import 'package:estateval_pk/data/constants.dart';
import 'package:estateval_pk/data/sample_listings.dart';
import 'package:estateval_pk/services/predictor_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('listing ids are unique', () {
    final ids = kListings.map((l) => l.id).toSet();
    expect(ids.length, kListings.length);
  });

  test('every listing uses a known city and area', () {
    for (final l in kListings) {
      expect(kCities, contains(l.city), reason: l.id);
      expect(kAreas[l.city], contains(l.area), reason: l.id);
    }
  });

  test('placeholder predictor can price every listing', () async {
    final predictor = MockPricePredictor();
    for (final l in kListings) {
      final r = await predictor.predict(l.toInput());
      expect(r.price, greaterThan(0), reason: l.id);
    }
  });
}
