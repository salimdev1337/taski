import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_shimmer.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/enums/task_priority.dart';
import '../../domain/repositories/task_repository.dart';
import '../bloc/tasks_bloc.dart';
import '../widgets/add_edit_task_sheet.dart';
import '../widgets/stats_row.dart';
import '../widgets/task_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TasksBloc(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
      )..add(const TasksLoadRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TasksBloc, TasksState>(
      listener: (context, state) {
        if (state is TasksError) {
          AppSnackbar.showError(context, state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<TasksBloc>().add(const TasksLoadRequested());
            },
            child: CustomScrollView(
              slivers: [
                _buildAppBar(context),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Stats
                      if (state is TasksLoaded && state.stats != null) ...[
                        StatsRow(stats: state.stats!),
                        const SizedBox(height: 16),
                      ],
                      // Filter chips
                      _FilterChips(
                        currentFilter: state is TasksLoaded
                            ? state.filter
                            : const TaskFilter(),
                      ),
                      const SizedBox(height: 16),
                      // Content
                      if (state is TasksLoading) const LoadingShimmer(),
                      if (state is TasksLoaded) ...[
                        if (state.isEmpty)
                          const EmptyStateView(
                            title: 'No tasks yet',
                            message:
                                'Tap the + button to create your first task',
                            icon: Icons.task_alt_rounded,
                          )
                        else
                          ...state.tasks.map(
                            (task) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Dismissible(
                                key: Key(task.id),
                                direction: DismissDirection.endToStart,
                                background: _DeleteBackground(),
                                confirmDismiss: (_) =>
                                    _confirmDelete(context),
                                onDismissed: (_) {
                                  context
                                      .read<TasksBloc>()
                                      .add(TaskDeleted(task.id));
                                },
                                child: TaskCard(
                                  task: task,
                                  onTap: () => context.push(
                                    '/task/${task.id}',
                                    extra: task,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                      if (state is TasksError)
                        ErrorView(
                          message: state.message,
                          onRetry: () => context
                              .read<TasksBloc>()
                              .add(const TasksLoadRequested()),
                        ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () => AddEditTaskSheet.show(context),
            child: const Icon(Icons.add_rounded),
          ),
        );
      },
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final firstName = user?.fullName.split(' ').first ?? 'there';
    final initials = user != null
        ? user.fullName
            .trim()
            .split(' ')
            .where((s) => s.isNotEmpty)
            .take(2)
            .map((s) => s[0].toUpperCase())
            .join()
        : '?';

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return SliverAppBar(
      floating: true,
      pinned: false,
      expandedHeight: 72,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Row(
          children: [
            Expanded(
              child: Text(
                '$greeting, $firstName 👋',
                style: AppTextStyles.h3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary,
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('Delete task?'),
            content: const Text('This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.error),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

class _DeleteBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.delete_outline, color: AppColors.error),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final TaskFilter currentFilter;
  const _FilterChips({required this.currentFilter});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          AppChip(
            label: 'All',
            color: AppColors.primary,
            isSelected: currentFilter.priority == null,
            onTap: () => context.read<TasksBloc>().add(
                  const TasksFilterChanged(TaskFilter()),
                ),
          ),
          const SizedBox(width: 8),
          ...TaskPriority.values.map(
            (p) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AppChip(
                label: p.label,
                color: p.color,
                isSelected: currentFilter.priority == p,
                onTap: () => context.read<TasksBloc>().add(
                      TasksFilterChanged(TaskFilter(priority: p)),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
