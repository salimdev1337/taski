import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/task_status.dart';
import '../bloc/tasks_bloc.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  Color _priorityColor() => task.priority.color;

  @override
  Widget build(BuildContext context) {
    final isDone = task.status == TaskStatus.done;

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Amber circle checkbox
              GestureDetector(
                onTap: () {
                  final newStatus =
                      isDone ? TaskStatus.todo : TaskStatus.done;
                  context.read<TasksBloc>().add(
                        TaskStatusToggled(task.id, newStatus),
                      );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppColors.primary : Colors.transparent,
                    border: Border.all(
                      color: isDone ? AppColors.primary : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTextStyles.body.copyWith(
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: isDone
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (task.category != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        task.category!,
                        style: AppTextStyles.caption
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                    const SizedBox(height: 8),
                    // Bottom row: time badge + priority badge
                    Row(
                      children: [
                        if (task.dueDate != null)
                          _Badge(
                            icon: Icons.schedule_outlined,
                            label: DateFormatter.relativeDate(task.dueDate!),
                            color: task.isOverdue
                                ? AppColors.error
                                : AppColors.textMuted,
                            bgColor: task.isOverdue
                                ? AppColors.error.withValues(alpha: 0.1)
                                : AppColors.surfaceVariant,
                          ),
                        const Spacer(),
                        _Badge(
                          label: task.priority.label,
                          color: _priorityColor(),
                          bgColor: _priorityColor().withValues(alpha: 0.12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Three-dot menu
              GestureDetector(
                onTap: () => _showMenu(context),
                child: const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.more_vert,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            child: Container(width: 3, color: _priorityColor()),
          ),
        ),
      ],
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<TasksBloc>(),
        child: _TaskQuickActions(task: task),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;
  final IconData? icon;

  const _Badge({
    required this.label,
    required this.color,
    required this.bgColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 3),
          ],
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}

class _TaskQuickActions extends StatelessWidget {
  final Task task;
  const _TaskQuickActions({required this.task});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.check_circle_outline,
                color: AppColors.success),
            title: Text(
              task.status == TaskStatus.done
                  ? 'Mark as To Do'
                  : 'Mark as Done',
            ),
            onTap: () {
              final newStatus = task.status == TaskStatus.done
                  ? TaskStatus.todo
                  : TaskStatus.done;
              context.read<TasksBloc>().add(
                    TaskStatusToggled(task.id, newStatus),
                  );
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading:
                const Icon(Icons.delete_outline, color: AppColors.error),
            title: const Text('Delete'),
            onTap: () {
              context.read<TasksBloc>().add(TaskDeleted(task.id));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
