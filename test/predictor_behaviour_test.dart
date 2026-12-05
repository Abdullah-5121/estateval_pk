import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/services/predictor_service.dart';
import 'package:flutter_test/flutter_test.dart';

PropertyInput _input({String type = 'House', double size = 10, String city = 'Lahore', String area = 'DHA Phase 6'}) =>
    PropertyInput(
      city: city,
      area: area,
      type: type,
      bedrooms: 4,
      bathrooms: 3,
      size: size,
      unit: AreaUnit.marla,
    );

void main() {
  final predictor = MockPricePredictor();

  test('a bigger property costs more', () async {
    final small = await predictor.predict(_input(size: 5));
    final big = await predictor.predict(_input(size: 20));
    expect(big.price, greaterThan(small.price));
  });

  test('a house costs more than a flat or a plot of the same size', () async {
    final house = await predictor.predict(_input(type: 'House'));
    final flat = await predictor.predict(_input(type: 'Flat'));
    final plot = await predictor.predict(_input(type: 'Plot'));
    expect(house.price, greaterThan(flat.price));
    expect(house.price, greaterThan(plot.price));
  });

  test('a pricier area costs more', () async {
    final gulberg = await predictor.predict(_input(area: 'Gulberg III'));
    final bahria = await predictor.predict(_input(area: 'Bahria Town'));
    expect(gulberg.price, greaterThan(bahria.price));
  });

  test('range brackets the price and results are flagged as placeholder', () async {
    final r = await predictor.predict(_input());
    expect(r.low, lessThan(r.price));
    expect(r.high, greaterThan(r.price));
    expect(r.confidence, inInclusiveRange(0, 1));
    expect(r.isPlaceholder, isTrue);
  });

  test('an unknown area still returns a price instead of crashing', () async {
    final r = await predictor.predict(_input(area: 'Nowhere Town'));
    expect(r.price, greaterThan(0));
  });
}
