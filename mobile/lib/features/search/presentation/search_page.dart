import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../../tasks/domain/repositories/task_repository.dart';
import '../../tasks/presentation/bloc/tasks_bloc.dart';
import '../../tasks/presentation/widgets/add_edit_task_sheet.dart';
import '../../tasks/presentation/widgets/task_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppConstants.searchDebounce, () {
      setState(() => _query = value.trim());
      context.read<TasksBloc>().add(
            TasksFilterChanged(TaskFilter(search: _query.isEmpty ? null : _query)),
          );
    });
  }

  void _clear() {
    _controller.clear();
    setState(() => _query = '');
    context
        .read<TasksBloc>()
        .add(const TasksFilterChanged(TaskFilter()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: 'Search tasks…',
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.textMuted),
            border: InputBorder.none,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: _clear,
                  )
                : null,
          ),
        ),
      ),
      body: BlocBuilder<TasksBloc, TasksState>(
        builder: (context, state) {
          if (state is TasksLoading) return const LoadingShimmer();

          if (state is TasksLoaded) {
            if (_query.isEmpty) {
              return Center(
                child: Text(
                  'Start typing to search',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textMuted),
                ),
              );
            }
            if (state.isEmpty) {
              return const EmptyStateView(
                title: 'No results',
                message: 'Try a different search term',
                icon: Icons.search_off_rounded,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) => TaskCard(
                task: state.tasks[i],
                onTap: () => AddEditTaskSheet.show(
                  context,
                  task: state.tasks[i],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
