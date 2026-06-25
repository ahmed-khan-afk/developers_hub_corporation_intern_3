import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirestoreDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _userId;

  FirestoreDataSource(this._userId);

  CollectionReference get _tasksRef =>
      _db.collection('users').doc(_userId).collection('tasks');

  Stream<List<TaskModel>> tasksStream() {
    return _tasksRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => TaskModel.fromJson(d.data() as Map<String, dynamic>))
            .toList());
  }

  Future<void> addTask(TaskModel task) async {
    await _tasksRef.doc(task.id).set(task.toJson());
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasksRef.doc(task.id).update(task.toJson());
  }

  Future<void> deleteTask(String id) async {
    await _tasksRef.doc(id).delete();
  }
}