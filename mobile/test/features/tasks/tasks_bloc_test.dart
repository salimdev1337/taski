import 'package:dartz/dartz.dart' hide Task;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taski/core/errors/failures.dart';
import 'package:taski/features/tasks/domain/entities/task.dart';
import 'package:taski/features/tasks/domain/enums/task_priority.dart';
import 'package:taski/features/tasks/domain/enums/task_status.dart';
import 'package:taski/features/tasks/domain/repositories/task_repository.dart';
import 'package:taski/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:taski/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:taski/features/tasks/domain/usecases/get_stats_usecase.dart';
import 'package:taski/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:taski/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:taski/features/tasks/presentation/bloc/tasks_bloc.dart';

// ── Mocks ────────────────────────────────────────────────────────────────────
class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}

class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}

class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}

class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}

class MockGetStatsUseCase extends Mock implements GetStatsUseCase {}

// ── Fixtures ──────────────────────────────────────────────────────────────────
final testTask = Task(
  id: 'task-1',
  title: 'Test Task',
  status: TaskStatus.todo,
  priority: TaskPriority.medium,
  position: 0,
  userId: 'user-1',
  createdAt: DateTime(2025, 1, 1),
  updatedAt: DateTime(2025, 1, 1),
);

const testStats = TaskStats(
  total: 1,
  byStatus: {'todo': 1},
  byPriority: {'medium': 1},
  overdueCount: 0,
);

const testFilter = TaskFilter();

void main() {
  late TasksBloc bloc;
  late MockGetTasksUseCase mockGetTasks;
  late MockCreateTaskUseCase mockCreate;
  late MockUpdateTaskUseCase mockUpdate;
  late MockDeleteTaskUseCase mockDelete;
  late MockGetStatsUseCase mockGetStats;

  setUp(() {
    registerFallbackValue(testFilter);
    registerFallbackValue(
      const CreateTaskParams(title: ''),
    );
    registerFallbackValue(
      const UpdateTaskParams(id: ''),
    );
    mockGetTasks = MockGetTasksUseCase();
    mockCreate = MockCreateTaskUseCase();
    mockUpdate = MockUpdateTaskUseCase();
    mockDelete = MockDeleteTaskUseCase();
    mockGetStats = MockGetStatsUseCase();
    bloc = TasksBloc(
        mockGetTasks, mockCreate, mockUpdate, mockDelete, mockGetStats);
  });

  tearDown(() => bloc.close());

  test('initial state is TasksInitial', () {
    expect(bloc.state, const TasksInitial());
  });

  group('TasksLoadRequested', () {
    test('emits [Loading, Loaded] on success', () async {
      when(() => mockGetTasks(any())).thenAnswer(
        (_) async => Right(
          TaskListResult(
            items: [testTask],
            total: 1,
            page: 1,
            size: 20,
          ),
        ),
      );
      when(() => mockGetStats()).thenAnswer(
        (_) async => const Right(testStats),
      );

      bloc.add(const TasksLoadRequested());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          const TasksLoading(),
          isA<TasksLoaded>().having(
            (s) => s.tasks.length,
            'tasks count',
            1,
          ),
        ]),
      );
    });

    test('emits [Loading, Error] on failure', () async {
      when(() => mockGetTasks(any())).thenAnswer(
        (_) async => const Left(ServerFailure('Server error')),
      );
      when(() => mockGetStats()).thenAnswer(
        (_) async => const Left(ServerFailure('Server error')),
      );

      bloc.add(const TasksLoadRequested());

      await expectLater(
        bloc.stream,
        emitsInOrder([
          const TasksLoading(),
          isA<TasksError>(),
        ]),
      );
    });
  });

  group('TaskCreated', () {
    test('creates task and reloads', () async {
      when(() => mockCreate(any())).thenAnswer(
        (_) async => Right(testTask),
      );
      when(() => mockGetTasks(any())).thenAnswer(
        (_) async => Right(
          TaskListResult(items: [testTask], total: 1, page: 1, size: 20),
        ),
      );
      when(() => mockGetStats()).thenAnswer(
        (_) async => const Right(testStats),
      );

      bloc.add(const TaskCreated(CreateTaskParams(title: 'New Task')));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          const TasksLoading(),
          isA<TasksLoaded>(),
        ]),
      );
    });
  });

  group('TaskDeleted', () {
    test('deletes task and reloads', () async {
      when(() => mockDelete(any())).thenAnswer(
        (_) async => const Right(null),
      );
      when(() => mockGetTasks(any())).thenAnswer(
        (_) async => const Right(
          TaskListResult(items: [], total: 0, page: 1, size: 20),
        ),
      );
      when(() => mockGetStats()).thenAnswer(
        (_) async => const Right(testStats),
      );

      bloc.add(const TaskDeleted('task-1'));

      await expectLater(
        bloc.stream,
        emitsInOrder([
          const TasksLoading(),
          isA<TasksLoaded>().having((s) => s.tasks, 'tasks', isEmpty),
        ]),
      );
    });
  });
}
