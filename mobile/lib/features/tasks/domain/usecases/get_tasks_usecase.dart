import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/task_repository.dart';

class GetTasksUseCase {
  final TaskRepository _repository;
  GetTasksUseCase(this._repository);

  Future<Either<Failure, TaskListResult>> call(TaskFilter filter) =>
      _repository.getTasks(filter);
}
