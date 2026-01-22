import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Tasks, Reminders])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future migrations here
      },
    );
  }

  // ==================== Task Operations ====================

  /// Get all tasks
  Future<List<Task>> getAllTasks() => select(tasks).get();

  /// Get all tasks as a stream
  Stream<List<Task>> watchAllTasks() => select(tasks).watch();

  /// Get tasks ordered by deadline
  Future<List<Task>> getTasksByDeadline() {
    return (select(
      tasks,
    )..orderBy([(t) => OrderingTerm.asc(t.deadline)])).get();
  }

  /// Get tasks by status
  Future<List<Task>> getTasksByStatus(String status) {
    return (select(tasks)..where((t) => t.status.equals(status))).get();
  }

  /// Get tasks by course code
  Future<List<Task>> getTasksByCourse(String courseCode) {
    return (select(tasks)..where((t) => t.courseCode.equals(courseCode))).get();
  }

  /// Get a single task by id
  Future<Task?> getTaskById(int id) {
    return (select(tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert a new task
  Future<int> insertTask(TasksCompanion task) {
    return into(tasks).insert(task);
  }

  /// Update a task
  Future<bool> updateTask(TasksCompanion task) {
    return update(tasks).replace(task);
  }

  /// Update task status
  Future<int> updateTaskStatus(int id, String status, {DateTime? completedAt}) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(status: Value(status), completedAt: Value(completedAt)),
    );
  }

  /// Delete a task
  Future<int> deleteTask(int id) {
    return (delete(tasks)..where((t) => t.id.equals(id))).go();
  }

  /// Get upcoming tasks (due within specified days)
  Future<List<Task>> getUpcomingTasks(int days) {
    final now = DateTime.now();
    final futureDate = now.add(Duration(days: days));
    return (select(tasks)
          ..where((t) => t.deadline.isBetweenValues(now, futureDate))
          ..orderBy([(t) => OrderingTerm.asc(t.deadline)]))
        .get();
  }

  /// Get overdue tasks
  Future<List<Task>> getOverdueTasks() {
    final now = DateTime.now();
    return (select(tasks)
          ..where((t) => t.deadline.isSmallerThanValue(now))
          ..where(
            (t) =>
                t.status.equals('notStarted') | t.status.equals('inProgress'),
          ))
        .get();
  }

  /// Get task statistics
  Future<Map<String, int>> getTaskStatistics() async {
    final allTasks = await getAllTasks();

    return {
      'total': allTasks.length,
      'notStarted': allTasks.where((t) => t.status == 'notStarted').length,
      'inProgress': allTasks.where((t) => t.status == 'inProgress').length,
      'completed': allTasks.where((t) => t.status == 'completed').length,
    };
  }

  /// Get tasks grouped by course
  Future<Map<String, List<Task>>> getTasksGroupedByCourse() async {
    final allTasks = await getAllTasks();
    final grouped = <String, List<Task>>{};

    for (final task in allTasks) {
      grouped.putIfAbsent(task.courseCode, () => []).add(task);
    }

    return grouped;
  }

  // ==================== Reminder Operations ====================

  /// Get all reminders for a task
  Future<List<Reminder>> getRemindersForTask(int taskId) {
    return (select(reminders)..where((r) => r.taskId.equals(taskId))).get();
  }

  /// Get all pending reminders
  Future<List<Reminder>> getPendingReminders() {
    final now = DateTime.now();
    return (select(reminders)
          ..where((r) => r.isTriggered.equals(false))
          ..where((r) => r.reminderTime.isBiggerThanValue(now))
          ..orderBy([(r) => OrderingTerm.asc(r.reminderTime)]))
        .get();
  }

  /// Insert a new reminder
  Future<int> insertReminder(RemindersCompanion reminder) {
    return into(reminders).insert(reminder);
  }

  /// Mark reminder as triggered
  Future<int> markReminderTriggered(int id) {
    return (update(reminders)..where((r) => r.id.equals(id))).write(
      const RemindersCompanion(isTriggered: Value(true)),
    );
  }

  /// Delete a reminder
  Future<int> deleteReminder(int id) {
    return (delete(reminders)..where((r) => r.id.equals(id))).go();
  }

  /// Delete all reminders for a task
  Future<int> deleteRemindersForTask(int taskId) {
    return (delete(reminders)..where((r) => r.taskId.equals(taskId))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'scholarflow.db'));
    return NativeDatabase.createInBackground(file);
  });
}
