import 'package:estateval_pk/data/sample_listings.dart';
import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/models/valuation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('verdictFor', () {
    test('within 7% is fair', () {
      expect(verdictFor(100, 100), PriceVerdict.fair);
      expect(verdictFor(105, 100), PriceVerdict.fair);
      expect(verdictFor(95, 100), PriceVerdict.fair);
    });
    test('cheaper than the estimate is below market', () {
      expect(verdictFor(80, 100), PriceVerdict.below);
    });
    test('dearer than the estimate is above market', () {
      expect(verdictFor(120, 100), PriceVerdict.above);
    });
  });

  group('PropertyInput', () {
    const kanal = PropertyInput(
      city: 'Lahore',
      area: 'Gulberg III',
      type: 'House',
      bedrooms: 5,
      bathrooms: 4,
      size: 1,
      unit: AreaUnit.kanal,
    );

    test('1 kanal is 20 marla', () => expect(kanal.marla, 20));

    test('json round trip keeps every field', () {
      final back = PropertyInput.fromJson(kanal.toJson());
      expect(back.city, 'Lahore');
      expect(back.area, 'Gulberg III');
      expect(back.bedrooms, 5);
      expect(back.bathrooms, 4);
      expect(back.unit, AreaUnit.kanal);
      expect(back.marla, 20);
    });

    test('summary mentions rooms for houses but not for plots', () {
      expect(kanal.summary, contains('bed'));
      const plot = PropertyInput(
        city: 'Islamabad',
        area: 'DHA Phase 2',
        type: 'Plot',
        bedrooms: 0,
        bathrooms: 0,
        size: 10,
        unit: AreaUnit.marla,
      );
      expect(plot.summary, isNot(contains('bed')));
    });
  });

  group('PredictionResult / ValuationRecord', () {
    const result = PredictionResult(
      price: 25000000,
      low: 22500000,
      high: 27500000,
      confidence: 0.85,
      pricePerMarla: 2500000,
      areaAvgPerMarla: 2000000,
      modelName: 'test',
    );

    test('vsAreaPct is the % above the area average', () {
      expect(result.vsAreaPct, closeTo(25, 1e-9));
    });

    test('missing optional fields get defaults', () {
      final r = PredictionResult.fromJson({
        'price': 1,
        'low': 1,
        'high': 1,
        'confidence': 0.5,
        'pricePerMarla': 1,
        'areaAvgPerMarla': 1,
      });
      expect(r.modelName, 'model');
      expect(r.isPlaceholder, isFalse);
    });

    test('record json round trip', () {
      final rec = ValuationRecord(
        id: 'r1',
        input: kListings.first.toInput(),
        result: result,
        createdAt: DateTime(2026, 11, 16, 10, 30),
        saved: true,
      );
      final back = ValuationRecord.fromJson(rec.toJson());
      expect(back.id, 'r1');
      expect(back.saved, isTrue);
      expect(back.createdAt, DateTime(2026, 11, 16, 10, 30));
      expect(back.result.price, 25000000);
      expect(back.input.city, kListings.first.city);
    });
  });

  test('Listing.toInput carries the listing details', () {
    final l = kListings.first;
    final i = l.toInput();
    expect(i.city, l.city);
    expect(i.area, l.area);
    expect(i.marla, l.marla);
  });
}
