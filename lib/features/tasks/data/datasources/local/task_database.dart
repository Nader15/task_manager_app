import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'task_database.g.dart';
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get description => text()();
  TextColumn get taskType => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DriftDatabase(tables: [Tasks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Get all tasks stream with search, filter, and sort
  Stream<List<Task>> watchTasksWithFilters({
    String? searchQuery,
    String? taskType,
    bool? isCompleted,
    String sortBy = 'createdAt',
    bool ascending = false,
  }) {
    return (select(tasks)
      ..where((tbl) {
        final conditions = <Expression<bool>>[];

        if (searchQuery != null && searchQuery.isNotEmpty) {
          conditions.add(
            tbl.title.contains(searchQuery) |
            tbl.description.contains(searchQuery),
          );
        }

        if (taskType != null && taskType.isNotEmpty) {
          conditions.add(tbl.taskType.equals(taskType));
        }

        if (isCompleted != null) {
          conditions.add(tbl.isCompleted.equals(isCompleted));
        }

        if (conditions.isEmpty) return const Constant(true);
        return conditions.reduce((a, b) => a & b);
      })
      ..orderBy([
            (tbl) {
          final column = sortBy == 'createdAt'
              ? tbl.createdAt
              : sortBy == 'title'
              ? tbl.title
              : tbl.updatedAt;
          return OrderingTerm(
            expression: column,
            mode: ascending ? OrderingMode.asc : OrderingMode.desc,
          );
        }
      ]))
        .watch();
  }

  // Insert single task
  Future<int> insertTask(TasksCompanion task) => into(tasks).insert(task);

  // Insert multiple tasks (for import)
  Future<void> insertTasks(List<TasksCompanion> taskList) async {
    await batch((batch) {
      batch.insertAll(tasks, taskList, mode: InsertMode.insertOrReplace);
    });
  }

  // Update task
  Future<bool> updateTask(Task task) => update(tasks).replace(task);

  // Delete task
  Future<int> deleteTask(int id) =>
      (delete(tasks)..where((tbl) => tbl.id.equals(id))).go();


  // Get single task
  Future<Task?> getTaskById(int id) =>
      (select(tasks)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

  // Delete all tasks (for testing)
  Future<int> deleteAllTasks() => delete(tasks).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'tasks.sqlite'));
    return NativeDatabase(file);
  });
}