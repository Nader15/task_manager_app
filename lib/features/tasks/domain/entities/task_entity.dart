import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  final int? id;
  final String title;
  final String description;
  final String taskType;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskEntity({
    this.id,
    required this.title,
    required this.description,
    required this.taskType,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List get props => [
    id,
    title,
    description,
    taskType,
    isCompleted,
    createdAt,
    updatedAt,
  ];

  TaskEntity copyWith({
    int? id,
    String? title,
    String? description,
    String? taskType,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      taskType: taskType ?? this.taskType,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}