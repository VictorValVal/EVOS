import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evos/models/routine_completion.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoutineCompletionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('routine_completions');
  }

  String dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  Stream<List<RoutineCompletion>> getCompletionsByDate(DateTime date) {
    final key = dateKey(date);

    return _collection.where('dateKey', isEqualTo: key).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          return RoutineCompletion.fromMap(doc.id, doc.data());
        }).toList();
      },
    );
  }

  Stream<List<RoutineCompletion>> getAllCompletions() {
    return _collection.snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          return RoutineCompletion.fromMap(doc.id, doc.data());
        }).toList();
      },
    );
  }

  Future<void> completeRoutine({
    required String routineId,
    required String routineName,
    required DateTime date,
  }) async {
    final key = dateKey(date);

    final existing = await _collection
        .where('routineId', isEqualTo: routineId)
        .where('dateKey', isEqualTo: key)
        .get();

    if (existing.docs.isNotEmpty) {
      return;
    }

    await _collection.add(
      RoutineCompletion(
        id: '',
        routineId: routineId,
        routineName: routineName,
        dateKey: key,
        completedAt: DateTime.now(),
      ).toMap(),
    );
  }
}