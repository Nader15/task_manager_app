import 'package:dartz/dartz.dart';
import '../../../../core/errors/app_failures.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local/task_database.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final AppDatabase database;

  TaskRepositoryImpl(this.database);

  @override
  Stream<Either<Failure, List<TaskEntity>>> watchTasks({
    String? searchQuery,
    String? taskType,
    bool? isCompleted,
    String sortBy = 'createdAt',
    bool ascending = false,
  }) {
    try {
      return database
          .watchTasksWithFilters(
        searchQuery: searchQuery,
        taskType: taskType,
        isCompleted: isCompleted,
        sortBy: sortBy,
        ascending: ascending,
      )
          .map((tasks) {
        final List<TaskEntity> entityList =
        tasks.map<TaskEntity>((t) => t.toEntity()).toList();
        return Right<Failure, List<TaskEntity>>(entityList);
      })
          .handleError((error) {
        return Stream.value(
          Left<Failure, List<TaskEntity>>(
            DatabaseFailure(error.toString()),
          ),
        );
      });
    } catch (e) {
      return Stream.value(
        Left<Failure, List<TaskEntity>>(
          DatabaseFailure(e.toString()),
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> addTask(TaskEntity task) async {
    try {
      final id = await database.insertTask(task.toCompanion());
      return Right<Failure, int>(id);
    } catch (e) {
      return Left<Failure, int>(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateTask(TaskEntity task) async {
    try {
      final result = await database.updateTask(task.toTask());
      return Right<Failure, bool>(result);
    } catch (e) {
      return Left<Failure, bool>(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> deleteTask(int id) async {
    try {
      final result = await database.deleteTask(id);
      return Right<Failure, int>(result);
    } catch (e) {
      return Left<Failure, int>(DatabaseFailure(e.toString()));
    }
  }


  @override
  Future<Either<Failure, int>> deleteAllTasks() async {
    try {
      final result = await database.deleteAllTasks();
      return Right<Failure, int>(result);
    } catch (e) {
      return Left<Failure, int>(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity?>> getTaskById(int id) async {
    try {
      final task = await database.getTaskById(id);
      return Right<Failure, TaskEntity?>(task?.toEntity());
    } catch (e) {
      return Left<Failure, TaskEntity?>(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> importTasks(List<TaskEntity> tasks) async {
    try {
      final companions = tasks.map((t) => t.toCompanion()).toList();
      await database.insertTasks(companions);
      return const Right<Failure, void>(null);
    } catch (e) {
      return Left<Failure, void>(DatabaseFailure(e.toString()));
    }
  }
}