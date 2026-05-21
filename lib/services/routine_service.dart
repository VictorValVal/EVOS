import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evos/models/routine.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoutineService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection('users').doc(_uid).collection('routines');
  }

  Stream<List<Routine>> getRoutines() {
    return _collection.orderBy('createdAt', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return Routine.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Future<void> addRoutine({
    required String name,
    required List<String> exerciseIds,
    required List<int> weekdays,
  }) async {
    await _collection.add(
      Routine(
        id: '',
        name: name,
        exerciseIds: exerciseIds,
        weekdays: weekdays,
        createdAt: DateTime.now(),
      ).toMap(),
    );
  }

  Future<void> deleteRoutine(String id) async {
    await _collection.doc(id).delete();
  }

  Future<void> updateRoutine({
    required String id,
    required String name,
    required List<String> exerciseIds,
    required List<int> weekdays,
  }) async {
    await _collection.doc(id).update({
      'name': name,
      'exerciseIds': exerciseIds,
      'weekdays': weekdays,
    });
  }
}
