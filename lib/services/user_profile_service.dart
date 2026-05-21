import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evos/models/user_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get _doc {
    return _firestore.collection('users').doc(_uid);
  }

  Stream<UserProfile?> getProfile() {
    return _doc.snapshots().map((snapshot) {
      final data = snapshot.data();

      if (data == null || data['profileCompleted'] != true) {
        return null;
      }

      return UserProfile.fromMap(data);
    });
  }

  Future<bool> isProfileCompleted() async {
    final snapshot = await _doc.get();
    final data = snapshot.data();

    return data != null && data['profileCompleted'] == true;
  }

  Future<void> saveInitialProfile({
    required int age,
    required double height,
  }) async {
    final user = _auth.currentUser!;

    await _doc.set(
      {
        'uid': user.uid,
        'name': user.displayName ?? 'Usuario EVOS',
        'email': user.email ?? '',
        'age': age,
        'height': height,
        'profileCompleted': true,
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateProfile({
    required int age,
    required double height,
  }) async {
    await _doc.update({
      'age': age,
      'height': height,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}