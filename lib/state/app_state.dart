import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/property.dart';
import '../models/valuation.dart';
import '../services/predictor_service.dart';

/// DEMO auth only: one local account stored on the device.
/// Replace with Firebase Auth / your backend before shipping.
class UserAccount {
  UserAccount({required this.name, required this.email, required this.password});
  String name;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => {'name': name, 'email': email, 'password': password};
  factory UserAccount.fromJson(Map<String, dynamic> j) =>
      UserAccount(name: j['name'] as String, email: j['email'] as String, password: j['password'] as String);
}

class AppState extends ChangeNotifier {
  AppState(this._prefs, {PricePredictor? predictor}) : predictor = predictor ?? MockPricePredictor() {
    _load();
  }

  final SharedPreferences _prefs;

  /// The single model entry point - swap MockPricePredictor for your real model.
  final PricePredictor predictor;
  final Map<String, Future<PredictionResult>> _estimates = {};

  bool onboardingSeen = false;
  bool loggedIn = false;
  UserAccount? _account;
  ThemeMode themeMode = ThemeMode.light;
  AreaUnit areaUnit = AreaUnit.marla;
  bool priceAlerts = true;
  int tab = 0;
  final Set<String> savedListings = {};
  final List<ValuationRecord> history = [];

  String get userName => _account?.name ?? 'Guest';
  String get userEmail => _account?.email ?? '';
  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  int get savedValuationCount => history.where((r) => r.saved).length;

  void _load() {
    onboardingSeen = _prefs.getBool('onboardingSeen') ?? false;
    final acc = _prefs.getString('account');
    if (acc != null) {
      try {
        _account = UserAccount.fromJson(jsonDecode(acc) as Map<String, dynamic>);
      } catch (_) {}
    }
    loggedIn = (_prefs.getBool('loggedIn') ?? false) && _account != null;
    final tm = _prefs.getInt('themeMode');
    if (tm != null && tm >= 0 && tm < ThemeMode.values.length) themeMode = ThemeMode.values[tm];
    areaUnit = _prefs.getString('areaUnit') == 'kanal' ? AreaUnit.kanal : AreaUnit.marla;
    priceAlerts = _prefs.getBool('priceAlerts') ?? true;
    savedListings.addAll(_prefs.getStringList('savedListings') ?? const <String>[]);
    for (final s in _prefs.getStringList('history') ?? const <String>[]) {
      try {
        history.add(ValuationRecord.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {}
    }
  }

  // ---------------------------------------------------------------- auth
  void completeOnboarding() {
    onboardingSeen = true;
    _prefs.setBool('onboardingSeen', true);
    notifyListeners();
  }

  String? signUp(String name, String email, String password) {
    _account = UserAccount(name: name.trim(), email: email.trim(), password: password);
    loggedIn = true;
    tab = 0;
    _prefs.setString('account', jsonEncode(_account!.toJson()));
    _prefs.setBool('loggedIn', true);
    notifyListeners();
    return null;
  }

  String? logIn(String email, String password) {
    final a = _account;
    if (a == null) return 'No account found on this device. Please sign up first.';
    if (email.trim().toLowerCase() != a.email.toLowerCase() || password != a.password) {
      return 'Incorrect email or password.';
    }
    loggedIn = true;
    tab = 0;
    _prefs.setBool('loggedIn', true);
    notifyListeners();
    return null;
  }

  void logOut() {
    loggedIn = false;
    tab = 0;
    _prefs.setBool('loggedIn', false);
    notifyListeners();
  }

  void updateName(String name) {
    final a = _account;
    if (a == null || name.trim().isEmpty) return;
    a.name = name.trim();
    _prefs.setString('account', jsonEncode(a.toJson()));
    notifyListeners();
  }

  // ------------------------------------------------------------ settings
  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  void setThemeMode(ThemeMode m) {
    themeMode = m;
    _prefs.setInt('themeMode', m.index);
    notifyListeners();
  }

  void setAreaUnit(AreaUnit u) {
    areaUnit = u;
    _prefs.setString('areaUnit', u.name);
    notifyListeners();
  }

  void setPriceAlerts(bool v) {
    priceAlerts = v;
    _prefs.setBool('priceAlerts', v);
    notifyListeners();
  }

  // ------------------------------------------------------------ listings
  bool isSaved(String listingId) => savedListings.contains(listingId);

  void toggleSaved(String listingId) {
    if (!savedListings.remove(listingId)) savedListings.add(listingId);
    _prefs.setStringList('savedListings', savedListings.toList());
    notifyListeners();
  }

  /// Model estimate for a listing (cached per listing).
  Future<PredictionResult> estimateFor(Listing l) => _estimates.putIfAbsent(l.id, () => predictor.predict(l.toInput()));

  // ------------------------------------------------------------- history
  ValuationRecord addValuation(PropertyInput input, PredictionResult result) {
    final rec = ValuationRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      input: input,
      result: result,
      createdAt: DateTime.now(),
    );
    history.insert(0, rec);
    if (history.length > 50) history.removeLast();
    _persistHistory();
    notifyListeners();
    return rec;
  }

  void toggleValuationSaved(ValuationRecord r) {
    r.saved = !r.saved;
    _persistHistory();
    notifyListeners();
  }

  void deleteValuation(String id) {
    history.removeWhere((r) => r.id == id);
    _persistHistory();
    notifyListeners();
  }

  void clearHistory() {
    history.clear();
    _persistHistory();
    notifyListeners();
  }

  void _persistHistory() {
    _prefs.setStringList('history', history.map((r) => jsonEncode(r.toJson())).toList());
  }
}
