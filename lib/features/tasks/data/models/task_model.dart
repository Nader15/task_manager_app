import 'package:drift/drift.dart';
import '../../domain/entities/task_entity.dart';
import '../datasources/local/task_database.dart';
extension TaskToEntity on Task {
  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      taskType: taskType,
      isCompleted: isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension TaskEntityToCompanion on TaskEntity {
  TasksCompanion toCompanion() {
    return TasksCompanion(
      id: id != null ? Value(id!) : const Value.absent(),
      title: Value(title),
      description: Value(description),
      taskType: Value(taskType),
      isCompleted: Value(isCompleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }
}

extension TaskEntityToTask on TaskEntity {
  Task toTask() {
    return Task(
      id: id ?? 0,
      title: title,
      description: description,
      taskType: taskType,
      isCompleted: isCompleted,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}