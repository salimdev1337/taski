import 'package:dartz/dartz.dart' hide Task;

import '../../../../core/errors/failures.dart';
import '../entities/task.dart';
import '../enums/task_priority.dart';
import '../enums/task_status.dart';

class TaskFilter {
  final TaskStatus? status;
  final TaskPriority? priority;
  final String? category;
  final String? search;
  final int page;
  final int size;

  const TaskFilter({
    this.status,
    this.priority,
    this.category,
    this.search,
    this.page = 1,
    this.size = 20,
  });
}

class TaskListResult {
  final List<Task> items;
  final int total;
  final int page;
  final int size;

  const TaskListResult({
    required this.items,
    required this.total,
    required this.page,
    required this.size,
  });
}

class TaskStats {
  final int total;
  final Map<String, int> byStatus;
  final Map<String, int> byPriority;
  final int overdueCount;

  const TaskStats({
    required this.total,
    required this.byStatus,
    required this.byPriority,
    required this.overdueCount,
  });
}

abstract interface class TaskRepository {
  Future<Either<Failure, TaskListResult>> getTasks(TaskFilter filter);
  Future<Either<Failure, Task>> getTask(String id);
  Future<Either<Failure, Task>> createTask({
    required String title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  });
  Future<Either<Failure, Task>> updateTask(
    String id, {
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  });
  Future<Either<Failure, void>> deleteTask(String id);
  Future<Either<Failure, TaskStats>> getStats();
}
