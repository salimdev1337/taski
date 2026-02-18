import 'package:dartz/dartz.dart' hide Task;

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/task_priority.dart';
import '../../domain/enums/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource _remote;

  TaskRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, TaskListResult>> getTasks(TaskFilter filter) async {
    try {
      final data = await _remote.getTasks(filter);
      final items = (data['items'] as List)
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return Right(TaskListResult(
        items: items,
        total: data['total'] as int,
        page: data['page'] as int,
        size: data['size'] as int,
      ));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Task>> getTask(String id) async {
    try {
      final task = await _remote.getTask(id);
      return Right(task);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Task>> createTask({
    required String title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  }) async {
    try {
      final task = await _remote.createTask(
        title: title,
        description: description,
        status: status,
        priority: priority,
        dueDate: dueDate,
        category: category,
      );
      return Right(task);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Task>> updateTask(
    String id, {
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  }) async {
    try {
      final task = await _remote.updateTask(
        id,
        title: title,
        description: description,
        status: status,
        priority: priority,
        dueDate: dueDate,
        category: category,
      );
      return Right(task);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String id) async {
    try {
      await _remote.deleteTask(id);
      return const Right(null);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, TaskStats>> getStats() async {
    try {
      final data = await _remote.getStats();
      return Right(TaskStats(
        total: data['total'] as int,
        byStatus: Map<String, int>.from(data['by_status'] as Map),
        byPriority: Map<String, int>.from(data['by_priority'] as Map),
        overdueCount: data['overdue_count'] as int,
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
