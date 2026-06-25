import 'package:equatable/equatable.dart';
import '../../domain/entities/task_entity.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}

class LoadTasksEvent extends TaskEvent {
  const LoadTasksEvent();
}

class AddTaskEvent extends TaskEvent {
  final TaskEntity task;
  const AddTaskEvent(this.task);
  @override
  List<Object?> get props => [task];
}

class UpdateTaskEvent extends TaskEvent {
  final TaskEntity task;
  const UpdateTaskEvent(this.task);
  @override
  List<Object?> get props => [task];
}

class DeleteTaskEvent extends TaskEvent {
  final String taskId;
  const DeleteTaskEvent(this.taskId);
  @override
  List<Object?> get props => [taskId];
}

class ToggleTaskEvent extends TaskEvent {
  final String taskId;
  const ToggleTaskEvent(this.taskId);
  @override
  List<Object?> get props => [taskId];
}

class FilterTasksEvent extends TaskEvent {
  final String filter; // 'all', 'active', 'completed'
  const FilterTasksEvent(this.filter);
  @override
  List<Object?> get props => [filter];
}
