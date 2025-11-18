import 'package:dartz/dartz.dart';
import '../../../../core/errors/app_failures.dart';
import '../entities/task_entity.dart';

abstract class TaskRepository {
  Stream<Either<Failure, List<TaskEntity>>> watchTasks({
    String? searchQuery,
    String? taskType,
    bool? isCompleted,
    String sortBy = 'createdAt',
    bool ascending = false,
  });

  Future<Either<Failure, int>> addTask(TaskEntity task);

  Future<Either<Failure, bool>> updateTask(TaskEntity task);

  Future<Either<Failure, int>> deleteTask(int id);

  Future<Either<Failure, int>> deleteAllTasks();

  Future<Either<Failure, TaskEntity?>> getTaskById(int id);

  Future<Either<Failure, void>> importTasks(List<TaskEntity> tasks);
}