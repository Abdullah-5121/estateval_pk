import 'auth_service.dart';

/// The user's data in the cloud database (Cloud Firestore in the real app).
/// Document layout: users/{uid} -> name, email, savedListings, history, updatedAt.
abstract class CloudStore {
  Future<void> saveProfile(AuthUser user);
  Future<Map<String, dynamic>?> loadData(String uid);
  Future<void> saveData(String uid, Map<String, dynamic> data);
}
