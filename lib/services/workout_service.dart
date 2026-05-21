import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evos/models/workout_log.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WorkoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('workout_logs');
  }

  Stream<List<WorkoutLog>> getWorkoutLogs() {
    return _collection.orderBy('date', descending: true).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          return WorkoutLog.fromMap(doc.id, doc.data());
        }).toList();
      },
    );
  }

  Stream<List<WorkoutLog>> getLogsByExercise(String exerciseId) {
  return _collection
      .where('exerciseId', isEqualTo: exerciseId)
      .snapshots()
      .map((snapshot) {
    final logs = snapshot.docs.map((doc) {
      return WorkoutLog.fromMap(doc.id, doc.data());
    }).toList();

    logs.sort((a, b) => a.date.compareTo(b.date));

    return logs;
  });
}

  Future<void> addWorkoutLog({
  required String exerciseId,
  required String exerciseName,
  required List<WorkoutSet> sets,
}) async {
  await _collection.add(
    WorkoutLog(
      id: '',
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      sets: sets,
      date: DateTime.now(),
    ).toMap(),
  );
}
}