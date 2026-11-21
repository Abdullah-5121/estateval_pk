import 'package:estateval_pk/core/format.dart';
import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/services/predictor_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatters', () {
    expect(formatPkr(48500000), 'PKR 4.85 Cr');
    expect(formatPkr(4850000), 'PKR 48.5 L');
    expect(formatPkrLong(40000000), 'PKR 4 Crore');
  });

  test('placeholder predictor returns a sane range', () async {
    const input = PropertyInput(
      city: 'Lahore',
      area: 'DHA Phase 6',
      type: 'House',
      bedrooms: 4,
      bathrooms: 3,
      size: 10,
      unit: AreaUnit.marla,
    );
    final r = await MockPricePredictor().predict(input);
    expect(r.price, greaterThan(0));
    expect(r.low, lessThan(r.price));
    expect(r.high, greaterThan(r.price));
    expect(r.isPlaceholder, isTrue);
  });

  test('kanal converts to 20 marla', () {
    const input = PropertyInput(
      city: 'Lahore', area: 'DHA Phase 6', type: 'House',
      bedrooms: 5, bathrooms: 4, size: 1, unit: AreaUnit.kanal,
    );
    expect(input.marla, 20);
  });
}
