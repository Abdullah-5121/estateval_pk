import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/property.dart';
import '../models/valuation.dart';
import '../services/auth_service.dart';
import '../services/cloud_store.dart';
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
  /// [auth] and [store] are optional: without them the app keeps the local demo login.
  /// With them (Firebase) sign-up / log-in / Google go through [AuthService] and the
  /// user's saved items and history are synced to [CloudStore].
  AppState(this._prefs, {PricePredictor? predictor, AuthService? auth, CloudStore? store})
      : predictor = predictor ?? MockPricePredictor(),
        _auth = auth,
        _store = store {
    _load();
  }

  final AuthService? _auth;
  final CloudStore? _store;
  AuthUser? _cloudUser;

  bool get cloudEnabled => _auth != null && _store != null;
  bool get isCloudUser => _cloudUser != null;

  final SharedPreferences _prefs;

  /// The single model entry point - swap MockPricePredictor for your real model.
  final PricePredictor predictor;
  final Map<String, PredictionResult> _estimates = {};
  final MockPricePredictor _local = MockPricePredictor();

  // ------------------------------------------------------- profile photo
  /// Profile picture, stored as a small JPEG (base64) in this device and in Firestore.
  String? _photoB64;
  Uint8List? photoBytes;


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
    final restored = cloudEnabled && _prefs.getString('authMode') == 'cloud' ? _auth!.currentUser : null;
    if (restored != null) {
      _cloudUser = restored;
      _account = UserAccount(name: restored.name, email: restored.email, password: '');
      loggedIn = true;
    } else if (_prefs.getString('authMode') == 'cloud') {
      // The cloud session is gone (signed out elsewhere, or Firebase is unavailable).
      loggedIn = false;
      _account = null;
    }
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
    _loadPhoto(_prefs.getString('photo'));
    if (_cloudUser != null && _cloudUser!.emailVerified) unawaited(_syncFromCloud());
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
    if (_cloudUser != null) {
      // Cloud account: end the Firebase session and remove this user's data from the device.
      final auth = _auth;
      if (auth != null) unawaited(auth.logOut().catchError((Object _) {}));
      _cloudUser = null;
      _account = null;
      history.clear();
      savedListings.clear();
      _prefs.remove('authMode');
      _prefs.remove('history');
      _prefs.remove('savedListings');
      _prefs.remove('photo');
      _photoB64 = null;
      photoBytes = null;
    }
    loggedIn = false;
    tab = 0;
    _prefs.setBool('loggedIn', false);
    notifyListeners();
  }

  void updateName(String name) {
    final a = _account;
    if (a == null || name.trim().isEmpty) return;
    a.name = name.trim();
    final u = _cloudUser;
    if (u != null) {
      _cloudUser = AuthUser(uid: u.uid, name: a.name, email: u.email, emailVerified: u.emailVerified);
      unawaited(_auth!.updateDisplayName(a.name).catchError((Object _) {}));
      unawaited(_store!.saveProfile(_cloudUser!).catchError((Object _) {}));
    } else {
      _prefs.setString('account', jsonEncode(a.toJson()));
    }
    notifyListeners();
  }

  // --------------------------------------------------------- cloud auth
  /// Each returns null on success or a message to show. Only call when [cloudEnabled].
  Future<String?> cloudSignUp(String name, String email, String password) async {
    final r = await _auth!.signUp(name, email, password);
    return _finishCloud(r);
  }

  Future<String?> cloudLogIn(String email, String password) async {
    final r = await _auth!.logIn(email, password);
    return _finishCloud(r);
  }

  Future<String?> cloudGoogleSignIn() async {
    final r = await _auth!.signInWithGoogle();
    return _finishCloud(r);
  }

  Future<String?> sendPasswordReset(String email) => _auth!.sendPasswordReset(email);

  // ------------------------------------------------------ email verification
  /// True for a signed-in email/password account whose email has not been confirmed yet.
  bool get needsEmailVerification => _cloudUser != null && !_cloudUser!.emailVerified;

  Future<String?> resendVerification() => _auth!.sendEmailVerification();

  /// Asks Firebase again. On success the account is marked verified and its cloud data is synced.
  Future<bool> checkEmailVerified() async {
    final u = _cloudUser;
    if (u == null) return false;
    if (u.emailVerified) return true;
    if (!await _auth!.refreshEmailVerified()) return false;
    _cloudUser = AuthUser(uid: u.uid, name: u.name, email: u.email, emailVerified: true);
    notifyListeners();
    await _syncFromCloud();
    return true;
  }

  Future<String?> _finishCloud(AuthResult r) async {
    final u = r.user;
    if (u == null) return r.error ?? 'Could not sign in.';
    _cloudUser = u;
    _account = UserAccount(name: u.name, email: u.email, password: '');
    loggedIn = true;
    tab = 0;
    _prefs.setString('authMode', 'cloud');
    _prefs.setBool('loggedIn', true);
    notifyListeners();
    try {
      await _store!.saveProfile(u);
    } catch (_) {
      // Profile will be written on the next successful sync.
    }
    if (u.emailVerified) await _syncFromCloud();
    return null;
  }

  // ---------------------------------------------------------- cloud sync
  /// Merges what is stored in the cloud with what is on this device, then uploads the result.
  /// Records are matched by id; a record counts as saved if it is saved on either side.
  Future<void> _syncFromCloud() async {
    final u = _cloudUser;
    final store = _store;
    if (u == null || store == null) return;
    try {
      final data = await store.loadData(u.uid);
      if (_cloudUser?.uid != u.uid) return; // user changed while loading
      if (data != null) {
        final cloudSaved = (data['savedListings'] as List?)?.whereType<String>() ?? const <String>[];
        savedListings.addAll(cloudSaved);
        final byId = {for (final r in history) r.id: r};
        for (final raw in (data['history'] as List?) ?? const []) {
          try {
            final rec = ValuationRecord.fromJson(Map<String, dynamic>.from(raw as Map));
            final mine = byId[rec.id];
            if (mine == null) {
              byId[rec.id] = rec;
            } else if (rec.saved) {
              mine.saved = true;
            }
          } catch (_) {}
        }
        final merged = byId.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        history
          ..clear()
          ..addAll(merged.take(50));
        _prefs.setStringList('savedListings', savedListings.toList());
        _persistLocalHistory();
        final cloudPhoto = data['photoB64'];
        if (cloudPhoto is String && cloudPhoto.isNotEmpty) {
          _loadPhoto(cloudPhoto);
          _prefs.setString('photo', cloudPhoto);
        }
        notifyListeners();
      }
      await _pushNow();
    } catch (_) {
      // Offline or rules not published yet: local data stays, next change retries.
    }
  }

  Future<void> _pushNow() async {
    final u = _cloudUser;
    final store = _store;
    if (u == null || store == null) return;
    await store.saveData(u.uid, {
      'savedListings': savedListings.toList(),
      'history': history.map((r) => r.toJson()).toList(),
      'photoB64': _photoB64 ?? '',
    });
  }

  void _pushCloud() {
    if (_cloudUser == null) return;
    unawaited(_pushNow().catchError((Object _) {}));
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
    _pushCloud();
    notifyListeners();
  }

  /// Model estimate for a listing (cached per listing).
  /// Instant local estimate for a listing (same fair-price table the model is trained on).
  PredictionResult localEstimate(Listing l) => _estimates.putIfAbsent(l.id, () => _local.estimate(l.toInput()));

  Future<PredictionResult> estimateFor(Listing l) async => localEstimate(l);

  // ---------------------------------------------------- online model estimates
  /// Asks the hosted model. When a server is configured, a result that came from the built-in
  /// fallback formula (isPlaceholder) means the server was not reached, so this throws
  /// [ModelOfflineException] instead of showing a pretend "model" estimate.
  Future<PredictionResult> predictOnline(PropertyInput input) async {
    final r = await predictor.predict(input);
    if (r.isPlaceholder && AppConfig.hasApi) throw const ModelOfflineException();
    return r;
  }

  /// The last model estimate we got for [l] (kept on the device), or null.
  PredictionResult? cachedModelEstimate(Listing l) {
    _loadMlCache();
    return _mlCache[l.id];
  }

  /// Model estimate for a listing: from the device cache if we have one, else from the server
  /// (and then cached for offline use). Throws [ModelOfflineException] when it cannot be reached.
  Future<PredictionResult> modelEstimateFor(Listing l, {bool force = false}) async {
    final hit = force ? null : cachedModelEstimate(l);
    if (hit != null) return hit;
    final r = await predictOnline(l.toInput());
    _mlCache[l.id] = r;
    unawaited(_prefs.setString('mlCache', jsonEncode({for (final e in _mlCache.entries) e.key: e.value.toJson()})));
    return r;
  }

  final Map<String, PredictionResult> _mlCache = {};
  bool _mlLoaded = false;

  void _loadMlCache() {
    if (_mlLoaded) return;
    _mlLoaded = true;
    try {
      final raw = _prefs.getString('mlCache');
      if (raw == null) return;
      (jsonDecode(raw) as Map<String, dynamic>).forEach((k, v) {
        _mlCache[k] = PredictionResult.fromJson(Map<String, dynamic>.from(v as Map));
      });
    } catch (_) {}
  }

  // ------------------------------------------------------- profile photo api
  /// [jpegBytes] must already be small (the picker resizes to 480 px). Returns an error text or null.
  Future<String?> setProfilePhoto(Uint8List jpegBytes) async {
    if (jpegBytes.length > 300 * 1024) return 'That picture is too large. Try another one.';
    _photoB64 = base64Encode(jpegBytes);
    photoBytes = jpegBytes;
    await _prefs.setString('photo', _photoB64!);
    notifyListeners();
    return _pushPhoto();
  }

  Future<String?> removeProfilePhoto() async {
    _photoB64 = null;
    photoBytes = null;
    await _prefs.remove('photo');
    notifyListeners();
    return _pushPhoto();
  }

  Future<String?> _pushPhoto() async {
    if (_cloudUser == null) return null;
    try {
      await _pushNow();
      return null;
    } catch (_) {
      return 'Saved on this phone. It will upload when you are online.';
    }
  }

  void _loadPhoto(String? b64) {
    if (b64 == null || b64.isEmpty) return;
    try {
      photoBytes = base64Decode(b64);
      _photoB64 = b64;
    } catch (_) {}
  }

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

  void _persistLocalHistory() {
    _prefs.setStringList('history', history.map((r) => jsonEncode(r.toJson())).toList());
  }

  void _persistHistory() {
    _persistLocalHistory();
    _pushCloud();
  }
}
