import 'package:drift/drift.dart';
import '../../domain/entities/reminder.dart' as entity;
import '../database/app_database.dart';

/// Repository for reminder operations
class ReminderRepository {
  final AppDatabase _database;

  ReminderRepository(this._database);

  /// Get all reminders for a task
  Future<List<entity.Reminder>> getRemindersForTask(int taskId) async {
    final dbReminders = await _database.getRemindersForTask(taskId);
    return dbReminders.map(_mapToEntity).toList();
  }

  /// Get all pending reminders
  Future<List<entity.Reminder>> getPendingReminders() async {
    final dbReminders = await _database.getPendingReminders();
    return dbReminders.map(_mapToEntity).toList();
  }

  /// Insert a new reminder
  Future<int> insertReminder(entity.Reminder reminder) async {
    final companion = _mapToCompanion(reminder);
    return _database.insertReminder(companion);
  }

  /// Mark reminder as triggered
  Future<void> markReminderTriggered(int id) async {
    await _database.markReminderTriggered(id);
  }

  /// Delete a reminder
  Future<void> deleteReminder(int id) async {
    await _database.deleteReminder(id);
  }

  /// Delete all reminders for a task
  Future<void> deleteRemindersForTask(int taskId) async {
    await _database.deleteRemindersForTask(taskId);
  }

  /// Map database Reminder to domain entity
  entity.Reminder _mapToEntity(Reminder dbReminder) {
    return entity.Reminder(
      id: dbReminder.id,
      taskId: dbReminder.taskId,
      reminderTime: dbReminder.reminderTime,
      isTriggered: dbReminder.isTriggered,
      message: dbReminder.message,
    );
  }

  /// Map domain entity to database companion
  RemindersCompanion _mapToCompanion(entity.Reminder reminder) {
    return RemindersCompanion(
      id: reminder.id != null ? Value(reminder.id!) : const Value.absent(),
      taskId: Value(reminder.taskId),
      reminderTime: Value(reminder.reminderTime),
      isTriggered: Value(reminder.isTriggered),
      message: Value(reminder.message),
    );
  }
}
