import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evos/models/exercise.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ExerciseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection('users').doc(_uid).collection('exercises');
  }

  Stream<List<Exercise>> getExercises() {
    return _collection.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return Exercise.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> addExercise({
    required String name,
    required String description,
  }) async {
    await _collection.add(
      Exercise(
        id: '',
        name: name,
        description: description,
        createdAt: DateTime.now(),
      ).toMap(),
    );
  }

  Future<void> deleteExercise(String id) async {
    await _collection.doc(id).delete();
  }

  Future<void> updateExercise({
    required String id,
    required String name,
    required String description,
  }) async {
    await _collection.doc(id).update({
      'name': name,
      'description': description,
    });
  }
}
