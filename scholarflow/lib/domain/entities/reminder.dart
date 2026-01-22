/// Reminder entity representing a task reminder
class Reminder {
  final int? id;
  final int taskId;
  final DateTime reminderTime;
  final bool isTriggered;
  final String? message;

  const Reminder({
    this.id,
    required this.taskId,
    required this.reminderTime,
    this.isTriggered = false,
    this.message,
  });

  /// Check if reminder is in the past
  bool get isPast => DateTime.now().isAfter(reminderTime);

  /// Check if reminder is pending (not triggered and not past)
  bool get isPending => !isTriggered && !isPast;

  /// Create a copy with updated fields
  Reminder copyWith({
    int? id,
    int? taskId,
    DateTime? reminderTime,
    bool? isTriggered,
    String? message,
  }) {
    return Reminder(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      reminderTime: reminderTime ?? this.reminderTime,
      isTriggered: isTriggered ?? this.isTriggered,
      message: message ?? this.message,
    );
  }

  @override
  String toString() {
    return 'Reminder(id: $id, taskId: $taskId, time: $reminderTime, triggered: $isTriggered)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Reminder && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Preset reminder options
enum ReminderPreset {
  fifteenMinutes('15 minutes before', Duration(minutes: 15)),
  thirtyMinutes('30 minutes before', Duration(minutes: 30)),
  oneHour('1 hour before', Duration(hours: 1)),
  threeHours('3 hours before', Duration(hours: 3)),
  oneDay('1 day before', Duration(days: 1)),
  twoDays('2 days before', Duration(days: 2)),
  oneWeek('1 week before', Duration(days: 7));

  final String label;
  final Duration duration;

  const ReminderPreset(this.label, this.duration);

  /// Calculate reminder time based on deadline
  DateTime getReminderTime(DateTime deadline) {
    return deadline.subtract(duration);
  }
}
