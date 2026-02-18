import 'package:dio/dio.dart';

import '../../domain/enums/task_priority.dart';
import '../../domain/enums/task_status.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

abstract interface class TaskRemoteDataSource {
  Future<Map<String, dynamic>> getTasks(TaskFilter filter);
  Future<TaskModel> getTask(String id);
  Future<TaskModel> createTask({
    required String title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  });
  Future<TaskModel> updateTask(
    String id, {
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  });
  Future<void> deleteTask(String id);
  Future<Map<String, dynamic>> getStats();
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final Dio _dio;

  TaskRemoteDataSourceImpl(this._dio);

  @override
  Future<Map<String, dynamic>> getTasks(TaskFilter filter) async {
    final response = await _dio.get(
      '/tasks',
      queryParameters: {
        if (filter.status != null) 'status': filter.status!.value,
        if (filter.priority != null) 'priority': filter.priority!.value,
        if (filter.category != null) 'category': filter.category,
        if (filter.search != null) 'search': filter.search,
        'page': filter.page,
        'size': filter.size,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<TaskModel> getTask(String id) async {
    final response = await _dio.get('/tasks/$id');
    return TaskModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<TaskModel> createTask({
    required String title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  }) async {
    final response = await _dio.post(
      '/tasks',
      data: {
        'title': title,
        if (description != null) 'description': description,
        if (status != null) 'status': status.value,
        if (priority != null) 'priority': priority.value,
        if (dueDate != null) 'due_date': dueDate.toIso8601String(),
        if (category != null) 'category': category,
      },
    );
    return TaskModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<TaskModel> updateTask(
    String id, {
    String? title,
    String? description,
    TaskStatus? status,
    TaskPriority? priority,
    DateTime? dueDate,
    String? category,
  }) async {
    final response = await _dio.patch(
      '/tasks/$id',
      data: {
        if (title != null) 'title': title,
        if (description != null) 'description': description,
        if (status != null) 'status': status.value,
        if (priority != null) 'priority': priority.value,
        if (dueDate != null) 'due_date': dueDate.toIso8601String(),
        if (category != null) 'category': category,
      },
    );
    return TaskModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _dio.delete('/tasks/$id');
  }

  @override
  Future<Map<String, dynamic>> getStats() async {
    final response = await _dio.get('/tasks/stats');
    return response.data as Map<String, dynamic>;
  }
}
