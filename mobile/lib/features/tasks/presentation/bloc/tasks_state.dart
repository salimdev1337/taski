part of 'tasks_bloc.dart';

sealed class TasksState {
  const TasksState();
}

class TasksInitial extends TasksState {
  const TasksInitial();
}

class TasksLoading extends TasksState {
  const TasksLoading();
}

class TasksLoaded extends TasksState {
  final List<Task> tasks;
  final TaskStats? stats;
  final TaskFilter filter;
  final int total;

  const TasksLoaded({
    required this.tasks,
    this.stats,
    required this.filter,
    required this.total,
  });

  bool get isEmpty => tasks.isEmpty;
}

class TasksError extends TasksState {
  final String message;
  const TasksError(this.message);
}
