import 'package:estateval_pk/core/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatPkr', () {
    test('crore', () => expect(formatPkr(48500000), 'PKR 4.85 Cr'));
    test('lakh', () => expect(formatPkr(4850000), 'PKR 48.5 L'));
    test('thousand', () => expect(formatPkr(25000), 'PKR 25 K'));
    test('small', () => expect(formatPkr(950), 'PKR 950'));
  });

  group('formatPkrLong', () {
    test('crore', () => expect(formatPkrLong(40000000), 'PKR 4 Crore'));
    test('lakh', () => expect(formatPkrLong(4850000), 'PKR 48.5 Lakh'));
  });

  test('formatSize drops .0', () {
    expect(formatSize(10), '10');
    expect(formatSize(7.5), '7.5');
  });

  test('formatDate', () => expect(formatDate(DateTime(2026, 11, 16)), '16 Nov 2026'));
}
