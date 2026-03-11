import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get a snapshot stream of a user's document
  Stream<DocumentSnapshot> getUserProfileStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  /// Get the user document as a Future
  Future<DocumentSnapshot> getUserProfile(String uid) async {
    return await _firestore.collection('users').doc(uid).get();
  }

  /// Check if a user document exists
  Future<bool> doesUserExist(String uid) async {
    final doc = await getUserProfile(uid);
    return doc.exists;
  }

  /// Save or update a user profile
  Future<void> saveUserProfile(String uid, Map<String, dynamic> data) async {
    // Merge true allows partial updates without overwriting the entire document
    await _firestore.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  /// Get the total number of users
  Future<int> getTotalUsersCount() async {
    final snapshot = await _firestore.collection('users').count().get();
    return snapshot.count ?? 0;
  }
  
  /// Save or update a booking document
  Future<void> saveBooking(String bookingId, Map<String, dynamic> data) async {
    await _firestore.collection('bookings').doc(bookingId).set(data);
  }

  // Future enhancements: add methods for bookings, questions, etc.
}
