import 'package:equatable/equatable.dart';

enum TaskPriority { low, medium, high, critical }
enum TaskStatus { todo, inProgress, completed }

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final String category;
  final DateTime createdAt;
  final DateTime? dueDate;
  final bool isCompleted;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.todo,
    this.category = 'Personal',
    required this.createdAt,
    this.dueDate,
    this.isCompleted = false,
  });

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    TaskPriority? priority,
    TaskStatus? status,
    String? category,
    DateTime? createdAt,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
    id, title, description, priority, status,
    category, createdAt, dueDate, isCompleted,
  ];
}
