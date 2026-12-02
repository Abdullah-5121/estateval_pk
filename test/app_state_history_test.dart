import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _input = PropertyInput(
  city: 'Lahore',
  area: 'DHA Phase 6',
  type: 'House',
  bedrooms: 4,
  bathrooms: 3,
  size: 10,
  unit: AreaUnit.marla,
);

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> addTwo(AppState s) async {
    final r = await s.predictor.predict(_input);
    s.addValuation(_input, r);
    // ids are timestamps; make sure the second one differs
    await Future<void>.delayed(const Duration(milliseconds: 5));
    s.addValuation(_input, r);
  }

  test('addValuation keeps the newest first and survives a restart', () async {
    final s = AppState(prefs);
    await addTwo(s);
    expect(s.history.length, 2);
    expect(s.history.first.createdAt.isAfter(s.history.last.createdAt) ||
        s.history.first.createdAt.isAtSameMomentAs(s.history.last.createdAt), isTrue);

    final restarted = AppState(prefs);
    expect(restarted.history.length, 2);
    expect(restarted.history.first.input.area, 'DHA Phase 6');
  });

  test('toggleValuationSaved flips the flag and is counted', () async {
    final s = AppState(prefs);
    await addTwo(s);
    expect(s.savedValuationCount, 0);
    s.toggleValuationSaved(s.history.first);
    expect(s.savedValuationCount, 1);
    s.toggleValuationSaved(s.history.first);
    expect(s.savedValuationCount, 0);
  });

  test('deleteValuation and clearHistory', () async {
    final s = AppState(prefs);
    await addTwo(s);
    s.deleteValuation(s.history.first.id);
    expect(s.history.length, 1);
    s.clearHistory();
    expect(s.history, isEmpty);
    expect(AppState(prefs).history, isEmpty);
  });

  test('saved listings toggle and persist', () {
    final s = AppState(prefs);
    expect(s.isSaved('l1'), isFalse);
    s.toggleSaved('l1');
    expect(s.isSaved('l1'), isTrue);
    expect(AppState(prefs).isSaved('l1'), isTrue);
    s.toggleSaved('l1');
    expect(s.isSaved('l1'), isFalse);
  });
}
