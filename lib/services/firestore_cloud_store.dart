import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_service.dart';
import 'cloud_store.dart';

/// Cloud Firestore implementation of [CloudStore]. Security rules (firestore.rules)
/// let a signed-in user read and write only their own users/{uid} document.
class FirestoreCloudStore implements CloudStore {
  FirestoreCloudStore({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  @override
  Future<void> saveProfile(AuthUser user) {
    return _doc(user.uid).set({
      'name': user.name,
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<Map<String, dynamic>?> loadData(String uid) async {
    final snap = await _doc(uid).get();
    return snap.data();
  }

  @override
  Future<void> saveData(String uid, Map<String, dynamic> data) {
    return _doc(uid).set({...data, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
  }
}
