import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/task_repository.dart';

class GetStatsUseCase {
  final TaskRepository _repository;
  GetStatsUseCase(this._repository);

  Future<Either<Failure, TaskStats>> call() => _repository.getStats();
}
