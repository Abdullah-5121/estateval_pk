import 'package:estateval_pk/services/auth_service.dart';
import 'package:estateval_pk/services/cloud_store.dart';
import 'package:estateval_pk/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Email/password sign-ups start unverified; "verifying" flips on the server side.
class _UnverifiedAuth implements AuthService {
  AuthUser? user;
  bool verifiedOnServer = false;
  int emailsSent = 0;

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthResult> signUp(String name, String email, String password) async {
    user = AuthUser(uid: 'u1', name: name, email: email, emailVerified: false);
    emailsSent++;
    return AuthResult.success(user!);
  }

  @override
  Future<AuthResult> logIn(String email, String password) async {
    user = AuthUser(uid: 'u1', name: 'Ali', email: email, emailVerified: verifiedOnServer);
    return AuthResult.success(user!);
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    user = const AuthUser(uid: 'g1', name: 'G', email: 'g@x.com');
    return AuthResult.success(user!);
  }

  @override
  Future<String?> sendPasswordReset(String email) async => null;

  @override
  Future<String?> sendEmailVerification() async {
    emailsSent++;
    return null;
  }

  @override
  Future<bool> refreshEmailVerified() async => verifiedOnServer;

  @override
  Future<void> updateDisplayName(String name) async {}

  @override
  Future<void> logOut() async => user = null;
}

class _Store implements CloudStore {
  final data = <String, Map<String, dynamic>>{};
  int loads = 0;

  @override
  Future<void> saveProfile(AuthUser user) async {}

  @override
  Future<Map<String, dynamic>?> loadData(String uid) async {
    loads++;
    return data[uid];
  }

  @override
  Future<void> saveData(String uid, Map<String, dynamic> d) async => data[uid] = Map.of(d);
}

void main() {
  late _UnverifiedAuth auth;
  late _Store store;

  Future<AppState> make() async {
    SharedPreferences.setMockInitialValues({});
    return AppState(await SharedPreferences.getInstance(), auth: auth, store: store);
  }

  setUp(() {
    auth = _UnverifiedAuth();
    store = _Store();
  });

  test('a new email sign-up needs verification and does not sync yet', () async {
    final s = await make();
    expect(await s.cloudSignUp('Sara', 'sara@x.com', 'abcdef'), isNull);
    expect(s.needsEmailVerification, true);
    expect(auth.emailsSent, 1);
    expect(store.loads, 0);
  });

  test('checkEmailVerified stays false until the link was opened', () async {
    final s = await make();
    await s.cloudSignUp('Sara', 'sara@x.com', 'abcdef');
    expect(await s.checkEmailVerified(), false);
    expect(s.needsEmailVerification, true);
  });

  test('after the link is opened the account is verified and synced', () async {
    final s = await make();
    await s.cloudSignUp('Sara', 'sara@x.com', 'abcdef');
    auth.verifiedOnServer = true;
    expect(await s.checkEmailVerified(), true);
    expect(s.needsEmailVerification, false);
    expect(store.loads, 1);
  });

  test('resend sends another email', () async {
    final s = await make();
    await s.cloudSignUp('Sara', 'sara@x.com', 'abcdef');
    expect(await s.resendVerification(), isNull);
    expect(auth.emailsSent, 2);
  });

  test('Google accounts never need verification', () async {
    final s = await make();
    await s.cloudGoogleSignIn();
    expect(s.needsEmailVerification, false);
  });

  test('logging in with an already verified account skips the verify screen', () async {
    auth.verifiedOnServer = true;
    final s = await make();
    await s.cloudLogIn('a@b.com', 'secret1');
    expect(s.needsEmailVerification, false);
  });
}
