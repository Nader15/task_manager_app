import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager_app/features/tasks/presentation/cubit/task_states.dart';
import '../../../../core/utils/debouncer.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/get_tasks_stream.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository repository;
  final Debouncer _searchDebouncer = Debouncer(milliseconds: 500);
  StreamSubscription? _tasksSubscription;

  TaskFilterParams _currentFilters = const TaskFilterParams();
  List<TaskEntity> _allTasks = []; // Keep track of all tasks for stats

  TaskCubit(this.repository) : super(TaskInitial());

  void loadTasks() {
    emit(TaskLoading());
    _subscribeToTasks(_currentFilters);
  }

  void _subscribeToTasks(TaskFilterParams params) {
    _tasksSubscription?.cancel();

    final stream = repository.watchTasks(
      searchQuery: params.searchQuery,
      taskType: params.taskType,
      isCompleted: params.isCompleted,
      sortBy: params.sortBy,
      ascending: params.ascending,
    );

    _tasksSubscription = stream.listen(
      (either) {
        either.fold(
          (failure) => emit(TaskError(failure.message)),
          (tasks) {
            _allTasks = tasks; // Store all tasks for statistics
            emit(TaskLoaded(tasks: tasks, filters: params));
          },
        );
      },
      onError: (error) {
        emit(TaskError(error.toString()));
      },
    );
  }

  // Search with debouncing
  void searchTasks(String query) {
    _searchDebouncer.run(() {
      _currentFilters = _currentFilters.copyWith(
        searchQuery: query.isEmpty ? null : query,
      );
      _subscribeToTasks(_currentFilters);
    });
  }

  // Filter by task type
  void filterByType(String? taskType) {
    if (taskType == null) {
      _currentFilters = TaskFilterParams(
          taskType: null,
          sortBy: _currentFilters.sortBy,
          ascending: _currentFilters.ascending,
          isCompleted: _currentFilters.isCompleted,
          searchQuery: _currentFilters.searchQuery);
    } else {
      _currentFilters = _currentFilters.copyWith(taskType: taskType);
    }
    _subscribeToTasks(_currentFilters);
  }

  // Filter by completion status
  void filterByStatus(bool? isCompleted) {
    if (isCompleted == null) {
      _currentFilters = TaskFilterParams(
          taskType: _currentFilters.taskType,
          sortBy: _currentFilters.sortBy,
          ascending: _currentFilters.ascending,
          isCompleted: null,
          searchQuery: _currentFilters.searchQuery);
    } else {
      _currentFilters = _currentFilters.copyWith(isCompleted: isCompleted);
    }

    _subscribeToTasks(_currentFilters);
  }

  // Sort tasks
  void sortTasks(String sortBy, bool ascending) {
    _currentFilters = _currentFilters.copyWith(
      sortBy: sortBy,
      ascending: ascending,
    );
    _subscribeToTasks(_currentFilters);
  }

  // Reset all filters and search
  void resetFilters() {
    _currentFilters = const TaskFilterParams();
    _subscribeToTasks(_currentFilters);
  }

  // Clear only search
  void clearSearch() {
    _currentFilters = _currentFilters.copyWith(searchQuery: null);
    _subscribeToTasks(_currentFilters);
  }

  // Clear only type filter
  void clearTypeFilter() {
    _currentFilters = _currentFilters.copyWith(taskType: null);
    _subscribeToTasks(_currentFilters);
  }

  // Clear only status filter
  void clearStatusFilter() {
    _currentFilters = _currentFilters.copyWith(isCompleted: null);
    _subscribeToTasks(_currentFilters);
  }

  // Get current filter state
  TaskFilterParams get currentFilters => _currentFilters;

  // Get task statistics
  TaskStatistics getTaskStatistics() {
    final totalTasks = _allTasks.length;
    final completedTasks = _allTasks.where((task) => task.isCompleted).length;
    final pendingTasks = totalTasks - completedTasks;

    return TaskStatistics(
      total: totalTasks,
      completed: completedTasks,
      pending: pendingTasks,
    );
  }

  // Add task
  Future<void> addTask(TaskEntity task) async {
    try {
      final result = await repository.addTask(task);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (_) => emit(const TaskOperationSuccess('Task added successfully')),
      );
    } catch (e) {
      emit(TaskError('Failed to add task: $e'));
    }
  }

  // Update task
  Future<void> updateTask(TaskEntity task) async {
    try {
      final result = await repository.updateTask(task);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (_) => emit(const TaskOperationSuccess('Task updated successfully')),
      );
    } catch (e) {
      emit(TaskError('Failed to update task: $e'));
    }
  }

  // Delete task
  Future<void> deleteTask(int id) async {
    try {
      final result = await repository.deleteTask(id);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (_) => emit(const TaskOperationSuccess('Task deleted successfully')),
      );
    } catch (e) {
      emit(TaskError('Failed to delete task: $e'));
    }
  }


  // Delete all tasks
  Future<void> deleteAllTasks() async {
    emit(TaskLoading());
    try {
      final result = await repository.deleteAllTasks();
      result.fold(
            (failure) => emit(TaskError(failure.message)),
            (count) {
          if (count > 0) {
            emit(TaskOperationSuccess('$count task${count != 1 ? 's' : ''} deleted successfully'));
          } else {
            emit(const TaskOperationSuccess('No tasks to delete'));
          }
          loadTasks(); // Reload to get updated empty list
        },
      );
    } catch (e) {
      emit(TaskError('Failed to delete all tasks: $e'));
    }
  }

  // Toggle task completion
  Future<void> toggleTaskCompletion(TaskEntity task) async {
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      updatedAt: DateTime.now(),
    );
    await updateTask(updatedTask);
  }

  // Import tasks (for bulk import)
  Future<void> importTasks(List<TaskEntity> tasks) async {
    emit(TaskLoading());
    try {
      final result = await repository.importTasks(tasks);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (_) {
          emit(const TaskOperationSuccess('Tasks imported successfully'));
          loadTasks(); // Reload to get updated list
        },
      );
    } catch (e) {
      emit(TaskError('Failed to import tasks: $e'));
    }
  }

  // Refresh tasks
  Future<void> refreshTasks() async {
    loadTasks();
  }

  @override
  Future<void> close() {
    _tasksSubscription?.cancel();
    _searchDebouncer.dispose();
    return super.close();
  }
}

// Task Statistics model
class TaskStatistics {
  final int total;
  final int completed;
  final int pending;

  const TaskStatistics({
    required this.total,
    required this.completed,
    required this.pending,
  });

  double get completionRate => total > 0 ? completed / total : 0.0;

  TaskStatistics copyWith({
    int? total,
    int? completed,
    int? pending,
  }) {
    return TaskStatistics(
      total: total ?? this.total,
      completed: completed ?? this.completed,
      pending: pending ?? this.pending,
    );
  }
}
