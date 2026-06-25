import 'package:equatable/equatable.dart';
import '../../domain/entities/task_entity.dart';

abstract class TaskState extends Equatable {
  const TaskState();
  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {
  const TaskInitial();
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskLoaded extends TaskState {
  final List<TaskEntity> tasks;
  final List<TaskEntity> filteredTasks;
  final String currentFilter;

  const TaskLoaded({
    required this.tasks,
    required this.filteredTasks,
    this.currentFilter = 'all',
  });

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t.isCompleted).length;
  int get activeTasks => tasks.where((t) => !t.isCompleted).length;
  double get completionRate =>
      totalTasks == 0 ? 0 : completedTasks / totalTasks;

  @override
  List<Object?> get props => [tasks, filteredTasks, currentFilter];
}

class TaskError extends TaskState {
  final String message;
  const TaskError(this.message);
  @override
  List<Object?> get props => [message];
}
