/// What the app needs from a login system. `AppState` only talks to this interface,
/// so the unit tests can use a fake and the app can run without Firebase.
class AuthUser {
  const AuthUser({required this.uid, required this.name, required this.email, this.emailVerified = true});

  final String uid;
  final String name;
  final String email;

  /// False for a fresh email/password sign-up until the person opens the link we email them.
  /// Google accounts are always verified.
  final bool emailVerified;
}

/// Either a signed-in user or a message that can be shown to the person.
class AuthResult {
  const AuthResult.success(this.user) : error = null;
  const AuthResult.failure(this.error) : user = null;

  final AuthUser? user;
  final String? error;

  bool get ok => user != null;
}

abstract class AuthService {
  /// The user restored from the last session, or null.
  AuthUser? get currentUser;

  Future<AuthResult> signUp(String name, String email, String password);
  Future<AuthResult> logIn(String email, String password);
  Future<AuthResult> signInWithGoogle();

  /// Returns null on success or a message to show.
  Future<String?> sendPasswordReset(String email);

  /// Emails a verification link to the signed-in user. Returns null on success or a message.
  Future<String?> sendEmailVerification();

  /// Re-reads the user from the server; true once the email has been verified.
  Future<bool> refreshEmailVerified();

  Future<void> updateDisplayName(String name);
  Future<void> logOut();
}
