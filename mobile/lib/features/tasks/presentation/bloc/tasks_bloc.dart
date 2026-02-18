import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../../domain/enums/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_stats_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';

part 'tasks_event.dart';
part 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final GetTasksUseCase _getTasks;
  final CreateTaskUseCase _createTask;
  final UpdateTaskUseCase _updateTask;
  final DeleteTaskUseCase _deleteTask;
  final GetStatsUseCase _getStats;

  TaskFilter _currentFilter = const TaskFilter();

  TasksBloc(
    this._getTasks,
    this._createTask,
    this._updateTask,
    this._deleteTask,
    this._getStats,
  ) : super(const TasksInitial()) {
    on<TasksLoadRequested>(_onLoad);
    on<TasksFilterChanged>(_onFilterChanged);
    on<TaskCreated>(_onCreate);
    on<TaskUpdated>(_onUpdate);
    on<TaskDeleted>(_onDelete);
    on<TaskStatusToggled>(_onToggleStatus);
  }

  Future<void> _onLoad(TasksLoadRequested event, Emitter<TasksState> emit) async {
    if (event.filter != null) _currentFilter = event.filter!;
    emit(const TasksLoading());
    await _loadTasks(emit);
  }

  Future<void> _onFilterChanged(
    TasksFilterChanged event,
    Emitter<TasksState> emit,
  ) async {
    _currentFilter = event.filter;
    emit(const TasksLoading());
    await _loadTasks(emit);
  }

  Future<void> _onCreate(TaskCreated event, Emitter<TasksState> emit) async {
    final result = await _createTask(event.params);
    result.fold(
      (f) => emit(TasksError(f.message)),
      (_) => add(TasksLoadRequested(filter: _currentFilter)),
    );
  }

  Future<void> _onUpdate(TaskUpdated event, Emitter<TasksState> emit) async {
    final result = await _updateTask(event.params);
    result.fold(
      (f) => emit(TasksError(f.message)),
      (_) => add(TasksLoadRequested(filter: _currentFilter)),
    );
  }

  Future<void> _onDelete(TaskDeleted event, Emitter<TasksState> emit) async {
    final result = await _deleteTask(event.id);
    result.fold(
      (f) => emit(TasksError(f.message)),
      (_) => add(TasksLoadRequested(filter: _currentFilter)),
    );
  }

  Future<void> _onToggleStatus(
    TaskStatusToggled event,
    Emitter<TasksState> emit,
  ) async {
    final result = await _updateTask(
      UpdateTaskParams(id: event.id, status: event.newStatus),
    );
    result.fold(
      (f) => emit(TasksError(f.message)),
      (_) => add(TasksLoadRequested(filter: _currentFilter)),
    );
  }

  Future<void> _loadTasks(Emitter<TasksState> emit) async {
    final tasksResult = await _getTasks(_currentFilter);
    final statsResult = await _getStats();

    tasksResult.fold(
      (f) => emit(TasksError(f.message)),
      (result) {
        final stats = statsResult.fold((_) => null, (s) => s);
        emit(TasksLoaded(
          tasks: List<Task>.from(result.items),
          stats: stats,
          filter: _currentFilter,
          total: result.total,
        ));
      },
    );
  }
}
