import 'package:dartz/dartz.dart' hide Task;

import '../../../../core/errors/failures.dart';
import '../entities/task.dart';
import '../enums/task_priority.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class CreateTaskParams {
  final String title;
  final String? description;
  final TaskStatus? status;
  final TaskPriority? priority;
  final DateTime? dueDate;
  final String? category;

  const CreateTaskParams({
    required this.title,
    this.description,
    this.status,
    this.priority,
    this.dueDate,
    this.category,
  });
}

class CreateTaskUseCase {
  final TaskRepository _repository;
  CreateTaskUseCase(this._repository);

  Future<Either<Failure, Task>> call(CreateTaskParams params) =>
      _repository.createTask(
        title: params.title,
        description: params.description,
        status: params.status,
        priority: params.priority,
        dueDate: params.dueDate,
        category: params.category,
      );
}
