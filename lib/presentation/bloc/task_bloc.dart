import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/task_repository.dart';
import '../../data/datasources/firestore_datasource.dart'; // 👈 add this import
import 'task_event.dart';
import 'task_state.dart';
import '../../domain/entities/task_entity.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _taskRepository;
  final FirestoreDataSource _firestoreDataSource; // 👈 add this field

  // 👇 update constructor to accept both dependencies
  TaskBloc(this._taskRepository, this._firestoreDataSource) : super(const TaskInitial()) {
    on<LoadTasksEvent>(_onLoadTasks);
    on<AddTaskEvent>(_onAddTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<ToggleTaskEvent>(_onToggleTask);
    on<FilterTasksEvent>(_onFilterTasks);
  }

  // 👇 CHANGED: uses emit.forEach() for real-time stream
  Future<void> _onLoadTasks(LoadTasksEvent event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    await emit.forEach(
      _firestoreDataSource.tasksStream(), // live Firestore stream
      onData: (tasks) {
        tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt)); // keep your sort
        return TaskLoaded(tasks: tasks, filteredTasks: tasks);
      },
      onError: (_, __) => const TaskError('Failed to load tasks'),
    );
  }

  // 👇 CHANGED: no longer calls add(LoadTasksEvent()) — stream handles refresh
  Future<void> _onAddTask(AddTaskEvent event, Emitter<TaskState> emit) async {
    try {
      await _taskRepository.addTask(event.task);
      // ✅ removed: add(const LoadTasksEvent()) — stream auto-updates
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onUpdateTask(UpdateTaskEvent event, Emitter<TaskState> emit) async {
    try {
      await _taskRepository.updateTask(event.task);
      // ✅ removed: add(const LoadTasksEvent())
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(DeleteTaskEvent event, Emitter<TaskState> emit) async {
    try {
      await _taskRepository.deleteTask(event.taskId);
      // ✅ removed: add(const LoadTasksEvent())
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onToggleTask(ToggleTaskEvent event, Emitter<TaskState> emit) async {
    try {
      await _taskRepository.toggleTaskCompletion(event.taskId);
      // ✅ removed: add(const LoadTasksEvent())
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  // 👇 UNCHANGED — filter still works on the loaded state
  void _onFilterTasks(FilterTasksEvent event, Emitter<TaskState> emit) {
    if (state is TaskLoaded) {
      final loadedState = state as TaskLoaded;
      List<TaskEntity> filtered;

      switch (event.filter) {
        case 'active':
          filtered = loadedState.tasks.where((t) => !t.isCompleted).toList();
          break;
        case 'completed':
          filtered = loadedState.tasks.where((t) => t.isCompleted).toList();
          break;
        default:
          filtered = loadedState.tasks;
      }

      emit(TaskLoaded(
        tasks: loadedState.tasks,
        filteredTasks: filtered,
        currentFilter: event.filter,
      ));
    }
  }
}