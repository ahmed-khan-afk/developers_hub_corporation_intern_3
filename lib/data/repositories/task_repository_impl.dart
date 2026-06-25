import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/firestore_datasource.dart'; // 👈 changed import
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final FirestoreDataSource _firestoreDataSource; // 👈 changed type

  TaskRepositoryImpl(this._firestoreDataSource); // 👈 changed type

  @override
  Future<List<TaskEntity>> getAllTasks() async {
    // 👇 one-shot fetch from Firestore stream (first emission)
    return await _firestoreDataSource.tasksStream().first;
  }

  @override
  Future<void> addTask(TaskEntity task) async {
    await _firestoreDataSource.addTask(TaskModel.fromEntity(task)); // 👈 direct Firestore call
  }

  @override
  Future<void> updateTask(TaskEntity task) async {
    await _firestoreDataSource.updateTask(TaskModel.fromEntity(task)); // 👈 direct Firestore call
  }

  @override
  Future<void> deleteTask(String id) async {
    await _firestoreDataSource.deleteTask(id); // 👈 direct Firestore call
  }

  @override
  Future<void> toggleTaskCompletion(String id) async {
    // 👇 fetch current task, flip isCompleted, then update
    final tasks = await _firestoreDataSource.tasksStream().first;
    final index = tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final updated = TaskModel.fromEntity(
        tasks[index].copyWith(isCompleted: !tasks[index].isCompleted),
      );
      await _firestoreDataSource.updateTask(updated);
    }
  }
}