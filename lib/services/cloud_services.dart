import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'auth_service.dart';
import 'cloud_store.dart';
import 'firebase_auth_service.dart';
import 'firestore_cloud_store.dart';

class CloudServices {
  const CloudServices(this.auth, this.store);

  final AuthService auth;
  final CloudStore store;
}

/// Starts Firebase. Returns null if it is not set up on this machine (for example
/// android/app/google-services.json is missing); the app then keeps the local demo login.
Future<CloudServices?> initCloudServices() async {
  try {
    await Firebase.initializeApp();
    return CloudServices(FirebaseAuthService(), FirestoreCloudStore());
  } catch (e) {
    debugPrint('Firebase is not available, using the local demo login: $e');
    return null;
  }
}
