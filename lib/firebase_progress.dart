import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirebaseProgressService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get the currently signed-in user, if any
  static User? get currentUser => _auth.currentUser;

  // Sign in the user with Google authentication, handling both web and mobile platforms
  static Future<UserCredential?> signInWithGoogle() async {
    final googleProvider = GoogleAuthProvider();
    if (kIsWeb) {
      return await _auth.signInWithPopup(googleProvider);
    }
    return await _auth.signInWithProvider(googleProvider);
  }

  // Sign out the currently signed-in user
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // Save the user's progress data to Firestore, merging it with existing data if present
  static Future<void> saveProgress(Map<String, dynamic> data) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // Load the user's progress data from Firestore, returning null if no data exists
  static Future<Map<String, dynamic>?> loadProgress() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  // Submit the user's score to the leaderboard, updating their best score and other relevant information
  static Future<void> submitScore({
    required int score,
    required int sectorIndex,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _db.collection('leaderboard').doc(user.uid);
    final existing = await docRef.get();
    final int previousBest = (existing.data()?['bestScore'] as int?) ?? 0;
    final int bestScore = score > previousBest ? score : previousBest;

    final String pilotName =
        (user.displayName != null && user.displayName!.trim().isNotEmpty)
        ? user.displayName!.trim()
        : (user.email?.split('@').first ?? 'Pilot');

    await docRef.set({
      'uid': user.uid,
      'pilotName': pilotName,
      'bestScore': bestScore,
      'lastScore': score,
      'sector': 'SECTOR 0${sectorIndex + 1}',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Stream the top 10 leaderboard entries, ordered by best score in descending order
  static Stream<QuerySnapshot> leaderboardStream() {
    return _db
        .collection('leaderboard')
        .orderBy('bestScore', descending: true)
        .limit(10)
        .snapshots();
  }
}
