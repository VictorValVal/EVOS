import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evos/models/body_progress.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('body_progress');
  }

  Stream<List<BodyProgress>> getBodyProgress() {
    return _collection.orderBy('date').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return BodyProgress.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  Future<void> addBodyProgress({
    required double weight,
    required String? photoUrl,
  }) async {
    await _collection.add({
      'weight': weight,
      'photoUrl': photoUrl,
      'date': DateTime.now().toIso8601String(),
    });
  }

  Future<void> deleteBodyProgress(String id) async {
    await _collection.doc(id).delete();
  }
}