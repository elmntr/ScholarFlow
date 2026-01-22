import 'package:drift/drift.dart';

/// Tasks table definition for Drift
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get courseCode => text()();
  TextColumn get taskType => text()();
  DateTimeColumn get deadline => dateTime()();
  DateTimeColumn get startDate => dateTime().nullable()();
  IntColumn get duration => integer().nullable()();
  TextColumn get status => text()();
  TextColumn get priority => text()();
  TextColumn get details => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

/// Reminders table definition for Drift
class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId => integer().references(Tasks, #id)();
  DateTimeColumn get reminderTime => dateTime()();
  BoolColumn get isTriggered => boolean().withDefault(const Constant(false))();
  TextColumn get message => text().nullable()();
}
