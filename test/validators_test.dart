import 'package:estateval_pk/data/constants.dart';
import 'package:estateval_pk/widgets/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
    });
    test('password', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
    test('required', () {
      expect(Validators.required('  ', 'Name'), 'Name is required');
      expect(Validators.required('Ali'), isNull);
    });
  });

  test('every city has areas', () {
    for (final c in kCities) {
      expect(kAreas[c], isNotEmpty, reason: c);
    }
  });
}
