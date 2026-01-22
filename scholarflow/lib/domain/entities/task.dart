/// Task status enumeration
enum TaskStatus {
  notStarted('Not Started'),
  inProgress('In Progress'),
  completed('Completed');

  final String label;
  const TaskStatus(this.label);

  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => TaskStatus.notStarted,
    );
  }
}

/// Task priority enumeration
enum Priority {
  low('Low'),
  medium('Medium'),
  high('High'),
  urgent('Urgent');

  final String label;
  const Priority(this.label);

  static Priority fromString(String value) {
    return Priority.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => Priority.medium,
    );
  }

  /// Calculate priority based on deadline proximity
  static Priority fromDeadline(DateTime deadline) {
    final now = DateTime.now();
    final difference = deadline.difference(now);

    if (difference.isNegative || difference.inDays == 0) {
      return Priority.urgent;
    } else if (difference.inDays <= 2) {
      return Priority.high;
    } else if (difference.inDays <= 7) {
      return Priority.medium;
    } else {
      return Priority.low;
    }
  }
}

/// Task entity representing a task in the domain layer
class Task {
  final int? id;
  final String title;
  final String courseCode;
  final String taskType;
  final DateTime deadline;
  final DateTime? startDate;
  final int? duration; // Duration in minutes
  final TaskStatus status;
  final Priority priority;
  final String details;
  final DateTime createdAt;
  final DateTime? completedAt;

  const Task({
    this.id,
    required this.title,
    required this.courseCode,
    required this.taskType,
    required this.deadline,
    this.startDate,
    this.duration,
    required this.status,
    required this.priority,
    required this.details,
    required this.createdAt,
    this.completedAt,
  });

  /// Check if task is overdue
  bool get isOverdue {
    return status != TaskStatus.completed && DateTime.now().isAfter(deadline);
  }

  /// Check if task is due today
  bool get isDueToday {
    final now = DateTime.now();
    return deadline.year == now.year &&
        deadline.month == now.month &&
        deadline.day == now.day;
  }

  /// Check if task is due this week
  bool get isDueThisWeek {
    final now = DateTime.now();
    final endOfWeek = now.add(Duration(days: 7 - now.weekday));
    return deadline.isBefore(endOfWeek) && deadline.isAfter(now);
  }

  /// Get days until deadline
  int get daysUntilDeadline {
    return deadline.difference(DateTime.now()).inDays;
  }

  /// Create a copy with updated fields
  Task copyWith({
    int? id,
    String? title,
    String? courseCode,
    String? taskType,
    DateTime? deadline,
    DateTime? startDate,
    int? duration,
    TaskStatus? status,
    Priority? priority,
    String? details,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      courseCode: courseCode ?? this.courseCode,
      taskType: taskType ?? this.taskType,
      deadline: deadline ?? this.deadline,
      startDate: startDate ?? this.startDate,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      details: details ?? this.details,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, course: $courseCode, status: ${status.label})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
