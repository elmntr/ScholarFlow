import 'package:drift/drift.dart';
import '../../domain/entities/task.dart' as entity;
import '../database/app_database.dart';

/// Repository for task operations
class TaskRepository {
  final AppDatabase _database;

  TaskRepository(this._database);

  /// Get all tasks as domain entities
  Future<List<entity.Task>> getAllTasks() async {
    final dbTasks = await _database.getAllTasks();
    return dbTasks.map(_mapToEntity).toList();
  }

  /// Watch all tasks as a stream
  Stream<List<entity.Task>> watchAllTasks() {
    return _database.watchAllTasks().map(
      (tasks) => tasks.map(_mapToEntity).toList(),
    );
  }

  /// Get tasks ordered by deadline
  Future<List<entity.Task>> getTasksByDeadline() async {
    final dbTasks = await _database.getTasksByDeadline();
    return dbTasks.map(_mapToEntity).toList();
  }

  /// Get tasks by status
  Future<List<entity.Task>> getTasksByStatus(entity.TaskStatus status) async {
    final dbTasks = await _database.getTasksByStatus(status.name);
    return dbTasks.map(_mapToEntity).toList();
  }

  /// Get tasks by course
  Future<List<entity.Task>> getTasksByCourse(String courseCode) async {
    final dbTasks = await _database.getTasksByCourse(courseCode);
    return dbTasks.map(_mapToEntity).toList();
  }

  /// Get a single task by id
  Future<entity.Task?> getTaskById(int id) async {
    final dbTask = await _database.getTaskById(id);
    return dbTask != null ? _mapToEntity(dbTask) : null;
  }

  /// Insert a new task
  Future<int> insertTask(entity.Task task) async {
    final companion = _mapToCompanion(task);
    return _database.insertTask(companion);
  }

  /// Update a task
  Future<void> updateTask(entity.Task task) async {
    if (task.id == null) return;
    final companion = _mapToCompanion(task);
    await _database.updateTask(companion);
  }

  /// Update task status
  Future<void> updateTaskStatus(int id, entity.TaskStatus status) async {
    final completedAt = status == entity.TaskStatus.completed
        ? DateTime.now()
        : null;
    await _database.updateTaskStatus(id, status.name, completedAt: completedAt);
  }

  /// Delete a task
  Future<void> deleteTask(int id) async {
    // Delete reminders first (foreign key constraint)
    await _database.deleteRemindersForTask(id);
    await _database.deleteTask(id);
  }

  /// Get upcoming tasks
  Future<List<entity.Task>> getUpcomingTasks({int days = 7}) async {
    final dbTasks = await _database.getUpcomingTasks(days);
    return dbTasks.map(_mapToEntity).toList();
  }

  /// Get overdue tasks
  Future<List<entity.Task>> getOverdueTasks() async {
    final dbTasks = await _database.getOverdueTasks();
    return dbTasks.map(_mapToEntity).toList();
  }

  /// Get task statistics
  Future<Map<String, int>> getTaskStatistics() {
    return _database.getTaskStatistics();
  }

  /// Get tasks grouped by course
  Future<Map<String, List<entity.Task>>> getTasksGroupedByCourse() async {
    final dbGroups = await _database.getTasksGroupedByCourse();
    return dbGroups.map(
      (key, value) => MapEntry(key, value.map(_mapToEntity).toList()),
    );
  }

  /// Map database Task to domain entity
  entity.Task _mapToEntity(Task dbTask) {
    return entity.Task(
      id: dbTask.id,
      title: dbTask.title,
      courseCode: dbTask.courseCode,
      taskType: dbTask.taskType,
      deadline: dbTask.deadline,
      startDate: dbTask.startDate,
      duration: dbTask.duration,
      status: entity.TaskStatus.fromString(dbTask.status),
      priority: entity.Priority.fromString(dbTask.priority),
      details: dbTask.details,
      createdAt: dbTask.createdAt,
      completedAt: dbTask.completedAt,
    );
  }

  /// Map domain entity to database companion
  TasksCompanion _mapToCompanion(entity.Task task) {
    return TasksCompanion(
      id: task.id != null ? Value(task.id!) : const Value.absent(),
      title: Value(task.title),
      courseCode: Value(task.courseCode),
      taskType: Value(task.taskType),
      deadline: Value(task.deadline),
      startDate: Value(task.startDate),
      duration: Value(task.duration),
      status: Value(task.status.name),
      priority: Value(task.priority.name),
      details: Value(task.details),
      createdAt: Value(task.createdAt),
      completedAt: Value(task.completedAt),
    );
  }
}
