import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('auth', () {
    test('logIn fails when no account exists', () {
      expect(AppState(prefs).logIn('a@b.com', 'secret1'), isNotNull);
    });

    test('signUp logs in; logOut then logIn works with the same account', () {
      final s = AppState(prefs);
      expect(s.signUp('Ali Khan', 'ali@example.com', 'secret1'), isNull);
      expect(s.loggedIn, isTrue);
      expect(s.userName, 'Ali Khan');
      expect(s.initials, 'AK');

      s.logOut();
      expect(s.loggedIn, isFalse);
      expect(s.logIn('ali@example.com', 'wrong'), isNotNull);
      expect(s.loggedIn, isFalse);
      expect(s.logIn('ALI@example.com', 'secret1'), isNull);
      expect(s.loggedIn, isTrue);
    });

    test('account survives a restart but login state follows logOut', () {
      final s = AppState(prefs);
      s.signUp('Ali Khan', 'ali@example.com', 'secret1');
      s.logOut();
      final restarted = AppState(prefs);
      expect(restarted.loggedIn, isFalse);
      expect(restarted.userEmail, 'ali@example.com');
    });

    test('onboarding flag persists', () {
      final s = AppState(prefs);
      expect(s.onboardingSeen, isFalse);
      s.completeOnboarding();
      expect(AppState(prefs).onboardingSeen, isTrue);
    });
  });

  group('settings', () {
    test('theme, area unit and alerts persist', () {
      final s = AppState(prefs);
      s.setThemeMode(ThemeMode.dark);
      s.setAreaUnit(AreaUnit.kanal);
      s.setPriceAlerts(false);

      final restarted = AppState(prefs);
      expect(restarted.themeMode, ThemeMode.dark);
      expect(restarted.areaUnit, AreaUnit.kanal);
      expect(restarted.priceAlerts, isFalse);
    });

    test('updateName ignores empty names', () {
      final s = AppState(prefs);
      s.signUp('Ali Khan', 'ali@example.com', 'secret1');
      s.updateName('   ');
      expect(s.userName, 'Ali Khan');
      s.updateName('Ali Raza');
      expect(s.userName, 'Ali Raza');
    });
  });
}
