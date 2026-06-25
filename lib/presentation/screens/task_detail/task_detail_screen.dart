import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/task_entity.dart';
import '../../bloc/task_bloc.dart';
import '../../bloc/task_event.dart';
import '../add_task/add_task_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final TaskEntity task;
  const TaskDetailScreen({super.key, required this.task});

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.low: return AppColors.priorityLow;
      case TaskPriority.medium: return AppColors.priorityMedium;
      case TaskPriority.high: return AppColors.priorityHigh;
      case TaskPriority.critical: return AppColors.priorityCritical;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColors = AppColors.categoryGradients[task.category] ??
        AppColors.categoryGradients['Other']!;
    final emoji = AppConstants.categoryEmojis[task.category] ?? '✨';
    final priorityColor = _priorityColor(task.priority);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.bgDark,
            leading: IconButton(
              icon: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit_rounded,
                      size: 16, color: Colors.white),
                ),
                onPressed: () => _openEdit(context),
              ),
              IconButton(
                icon: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.priorityCritical.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete_rounded,
                      size: 16, color: AppColors.priorityCritical),
                ),
                onPressed: () => _confirmDelete(context),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      categoryColors[0].withOpacity(0.3),
                      categoryColors[1].withOpacity(0.1),
                      AppColors.bgDark,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: categoryColors[0].withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                task.category,
                                style: TextStyle(
                                    color: categoryColors[0],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          task.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Content
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Status card
                _InfoCard(
                  children: [
                    _InfoRow(
                      icon: Icons.flag_rounded,
                      label: 'Priority',
                      value: task.priority.name.toUpperCase(),
                      valueColor: priorityColor,
                    ),
                    const Divider(color: AppColors.bgElevated, height: 24),
                    _InfoRow(
                      icon: Icons.check_circle_rounded,
                      label: 'Status',
                      value: task.isCompleted ? 'Completed ✓' : 'Active',
                      valueColor: task.isCompleted
                          ? AppColors.priorityLow
                          : AppColors.primaryLight,
                    ),
                    if (task.dueDate != null) ...[
                      const Divider(color: AppColors.bgElevated, height: 24),
                      _InfoRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'Due Date',
                        value: DateFormat('MMMM d, yyyy').format(task.dueDate!),
                        valueColor: task.dueDate!.isBefore(DateTime.now()) && !task.isCompleted
                            ? AppColors.priorityCritical
                            : AppColors.textPrimary,
                      ),
                    ],
                    const Divider(color: AppColors.bgElevated, height: 24),
                    _InfoRow(
                      icon: Icons.access_time_rounded,
                      label: 'Created',
                      value: DateFormat('MMM d, yyyy • h:mm a').format(task.createdAt),
                      valueColor: AppColors.textSecondary,
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1),
                const SizedBox(height: 16),
                // Description
                if (task.description.isNotEmpty)
                  _InfoCard(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.notes_rounded,
                              color: AppColors.primary, size: 18),
                          SizedBox(width: 8),
                          Text('Description',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              )),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        task.description,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1),
                const SizedBox(height: 24),
                // Toggle completion button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<TaskBloc>().add(ToggleTaskEvent(task.id));
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      task.isCompleted
                          ? Icons.refresh_rounded
                          : Icons.check_rounded,
                      color: Colors.white,
                    ),
                    label: Text(
                      task.isCompleted ? 'Mark as Active' : 'Mark as Complete',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: task.isCompleted
                          ? AppColors.priorityHigh
                          : AppColors.priorityLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                    ),
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.1),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _openEdit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<TaskBloc>(),
        child: AddTaskScreen(taskToEdit: task),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Task',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Are you sure you want to delete this task?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskBloc>().add(DeleteTaskEvent(task.id));
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.priorityCritical,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Delete',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.bgElevated),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 13)),
        const Spacer(),
        Text(value,
            style: TextStyle(
                color: valueColor,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}
