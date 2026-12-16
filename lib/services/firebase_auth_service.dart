import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_service.dart';

/// Email / password and Google sign-in through Firebase Authentication.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  static bool _googleReady = false;

  /// Only needed if Google sign-in complains that a server client id is missing:
  /// flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<Web client ID from the Firebase console>
  static const _serverClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  AuthUser? _map(User? u, {String? name}) {
    if (u == null) return null;
    final email = u.email ?? '';
    var n = (name ?? u.displayName ?? '').trim();
    if (n.isEmpty) n = email.contains('@') ? email.split('@').first : 'User';
    return AuthUser(uid: u.uid, name: n, email: email, emailVerified: u.emailVerified);
  }

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<AuthResult> signUp(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      final user = cred.user;
      if (user == null) return const AuthResult.failure('Could not create the account.');
      await user.updateDisplayName(name.trim());
      return AuthResult.success(_map(user, name: name)!);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_message(e));
    } catch (_) {
      return const AuthResult.failure('Something went wrong. Check your connection and try again.');
    }
  }

  @override
  Future<AuthResult> logIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      final user = _map(cred.user);
      if (user == null) return const AuthResult.failure('Could not log in.');
      return AuthResult.success(user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_message(e));
    } catch (_) {
      return const AuthResult.failure('Something went wrong. Check your connection and try again.');
    }
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    try {
      final google = GoogleSignIn.instance;
      if (!_googleReady) {
        await google.initialize(serverClientId: _serverClientId.isEmpty ? null : _serverClientId);
        _googleReady = true;
      }
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) return const AuthResult.failure('Google did not return a sign-in token.');
      final cred = await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      final user = _map(cred.user);
      if (user == null) return const AuthResult.failure('Could not sign in with Google.');
      return AuthResult.success(user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_message(e));
    } catch (_) {
      return const AuthResult.failure('Google sign-in was cancelled or failed. See docs/FIREBASE_SETUP.md.');
    }
  }

  @override
  Future<String?> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Something went wrong. Check your connection and try again.';
    }
  }

  @override
  Future<String?> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } catch (_) {
      return 'Something went wrong. Check your connection and try again.';
    }
  }

  @override
  Future<bool> refreshEmailVerified() async {
    try {
      await _auth.currentUser?.reload();
      return _auth.currentUser?.emailVerified ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name.trim());
  }

  @override
  Future<void> logOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Google was never used in this session.
    }
    await _auth.signOut();
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'weak-password':
        return 'Choose a stronger password (at least 6 characters).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Try again in a few minutes.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'quota-exceeded':
        return 'Firebase email limit reached for today. Try again tomorrow.';
      case 'requires-recent-login':
      case 'user-token-expired':
      case 'user-not-found-or-signed-out':
        return 'Please log out and log in again, then resend the email.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled in the Firebase console.';
      default:
        return 'Something went wrong (${e.code}).';
    }
  }
}
