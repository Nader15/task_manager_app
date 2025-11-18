// features/tasks/domain/usecases/get_tasks_stream.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/app_failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetTasksStream extends StreamUseCase<List<TaskEntity>, TaskFilterParams> {
  final TaskRepository repository;

  GetTasksStream(this.repository);

  @override
  Stream<Either<Failure, List<TaskEntity>>> call(TaskFilterParams params) {
    return repository.watchTasks(
      searchQuery: params.searchQuery,
      taskType: params.taskType,
      isCompleted: params.isCompleted,
      sortBy: params.sortBy,
      ascending: params.ascending,
    );
  }
}

class TaskFilterParams extends Equatable {
  final String? searchQuery;
  final String? taskType;
  final bool? isCompleted;
  final String sortBy;
  final bool ascending;

  const TaskFilterParams({
    this.searchQuery,
    this.taskType,
    this.isCompleted,
    this.sortBy = 'createdAt',
    this.ascending = false,
  });

  @override
  List<Object?> get props => [
    searchQuery,
    taskType,
    isCompleted,
    sortBy,
    ascending,
  ];

  TaskFilterParams copyWith({
    String? searchQuery,
    String? taskType,
    bool? isCompleted,
    String? sortBy,
    bool? ascending,
  }) {
    return TaskFilterParams(
      searchQuery: searchQuery ?? this.searchQuery,
      taskType: taskType ?? this.taskType,
      isCompleted: isCompleted ?? this.isCompleted,
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
    );
  }
}