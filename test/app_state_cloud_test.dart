import 'package:estateval_pk/models/property.dart';
import 'package:estateval_pk/models/valuation.dart';
import 'package:estateval_pk/services/auth_service.dart';
import 'package:estateval_pk/services/cloud_store.dart';
import 'package:estateval_pk/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuth implements AuthService {
  AuthUser? user;
  bool signedOut = false;
  final accounts = <String, String>{'a@b.com': 'secret1'};

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthResult> signUp(String name, String email, String password) async {
    if (accounts.containsKey(email)) return const AuthResult.failure('An account with this email already exists.');
    accounts[email] = password;
    user = AuthUser(uid: 'u-$email', name: name, email: email);
    return AuthResult.success(user!);
  }

  @override
  Future<AuthResult> logIn(String email, String password) async {
    if (accounts[email] != password) return const AuthResult.failure('Incorrect email or password.');
    user = AuthUser(uid: 'u-$email', name: 'Ali Khan', email: email);
    return AuthResult.success(user!);
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    user = const AuthUser(uid: 'g1', name: 'Google User', email: 'g@gmail.com');
    return AuthResult.success(user!);
  }

  @override
  Future<String?> sendPasswordReset(String email) async => accounts.containsKey(email) ? null : 'Incorrect email or password.';

  @override
  Future<String?> sendEmailVerification() async => null;

  @override
  Future<bool> refreshEmailVerified() async => true;

  @override
  Future<void> updateDisplayName(String name) async {}

  @override
  Future<void> logOut() async {
    signedOut = true;
    user = null;
  }
}

class FakeStore implements CloudStore {
  final data = <String, Map<String, dynamic>>{};
  final profiles = <String, AuthUser>{};

  @override
  Future<void> saveProfile(AuthUser user) async => profiles[user.uid] = user;

  @override
  Future<Map<String, dynamic>?> loadData(String uid) async => data[uid];

  @override
  Future<void> saveData(String uid, Map<String, dynamic> d) async => data[uid] = Map.of(d);
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeAuth auth;
  late FakeStore store;

  Future<AppState> make([Map<String, Object> prefsValues = const {}]) async {
    SharedPreferences.setMockInitialValues(prefsValues);
    final prefs = await SharedPreferences.getInstance();
    return AppState(prefs, auth: auth, store: store);
  }

  PredictionResult result() => const PredictionResult(
      price: 30000000, low: 28000000, high: 32000000, confidence: 0.9,
      pricePerMarla: 3000000, areaAvgPerMarla: 3000000, modelName: 'test');

  const input = PropertyInput(city: 'Lahore', area: 'DHA Phase 6', type: 'House', size: 10, unit: AreaUnit.marla, bedrooms: 3, bathrooms: 3);

  setUp(() {
    auth = FakeAuth();
    store = FakeStore();
  });

  test('cloudEnabled is false without services', () async {
    SharedPreferences.setMockInitialValues({});
    final s = AppState(await SharedPreferences.getInstance());
    expect(s.cloudEnabled, false);
  });

  test('sign up creates a profile and logs in', () async {
    final s = await make();
    expect(s.cloudEnabled, true);
    final err = await s.cloudSignUp('Sara Ahmed', 'sara@x.com', 'abcdef');
    expect(err, isNull);
    expect(s.loggedIn, true);
    expect(s.userName, 'Sara Ahmed');
    expect(store.profiles['u-sara@x.com']!.email, 'sara@x.com');
  });

  test('sign up with an existing email returns the error', () async {
    final s = await make();
    final err = await s.cloudSignUp('A', 'a@b.com', 'abcdef');
    expect(err, 'An account with this email already exists.');
    expect(s.loggedIn, false);
  });

  test('wrong password does not log in', () async {
    final s = await make();
    expect(await s.cloudLogIn('a@b.com', 'nope'), 'Incorrect email or password.');
    expect(s.loggedIn, false);
    expect(await s.cloudLogIn('a@b.com', 'secret1'), isNull);
    expect(s.loggedIn, true);
  });

  test('google sign-in logs in', () async {
    final s = await make();
    expect(await s.cloudGoogleSignIn(), isNull);
    expect(s.userEmail, 'g@gmail.com');
  });

  test('password reset passes the auth result through', () async {
    final s = await make();
    expect(await s.sendPasswordReset('a@b.com'), isNull);
    expect(await s.sendPasswordReset('zzz@b.com'), isNotNull);
  });

  test('saved listings and history are uploaded', () async {
    final s = await make();
    await s.cloudLogIn('a@b.com', 'secret1');
    s.toggleSaved('l1');
    await settle();
    expect(store.data['u-a@b.com']!['savedListings'], ['l1']);
    s.addValuation(input, result());
    await settle();
    expect((store.data['u-a@b.com']!['history'] as List).length, 1);
  });

  test('log in on a new device pulls cloud data and merges local data', () async {
    final first = await make();
    await first.cloudLogIn('a@b.com', 'secret1');
    first.toggleSaved('l1');
    first.addValuation(input, result());
    await settle();

    final second = await make();
    second.toggleSaved('l2'); // local-only item made before logging in
    await second.cloudLogIn('a@b.com', 'secret1');
    expect(second.savedListings, {'l1', 'l2'});
    expect(second.history.length, 1);
    expect((store.data['u-a@b.com']!['savedListings'] as List).toSet(), {'l1', 'l2'});
  });

  test('log out signs out of the cloud and clears this device', () async {
    final s = await make();
    await s.cloudLogIn('a@b.com', 'secret1');
    s.toggleSaved('l1');
    await settle();
    s.logOut();
    await settle();
    expect(auth.signedOut, true);
    expect(s.loggedIn, false);
    expect(s.savedListings, isEmpty);
    expect(s.history, isEmpty);
    expect(store.data['u-a@b.com']!['savedListings'], ['l1']); // still safe in the cloud
  });

  test('a cloud session is restored on the next start', () async {
    final s = await make();
    await s.cloudLogIn('a@b.com', 'secret1');
    final prefsNow = await SharedPreferences.getInstance();
    final restored = AppState(prefsNow, auth: auth, store: store);
    expect(restored.loggedIn, true);
    expect(restored.userEmail, 'a@b.com');
  });

  test('a cloud session whose Firebase user is gone is logged out', () async {
    final s = await make();
    await s.cloudLogIn('a@b.com', 'secret1');
    auth.user = null;
    final prefsNow = await SharedPreferences.getInstance();
    final restored = AppState(prefsNow, auth: auth, store: store);
    expect(restored.loggedIn, false);
  });
}
