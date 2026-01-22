import '../core/utils/text_parser.dart';
import '../domain/entities/task.dart';

/// Service for parsing text into tasks
class ParserService {
  /// Parse raw announcement text into structured tasks
  List<Task> parseAnnouncement(String rawText) {
    final parsedTasks = TextParser.parseText(rawText);

    return parsedTasks.map((parsed) {
      // Calculate priority based on deadline
      final priority = parsed.deadline != null
          ? Priority.fromDeadline(parsed.deadline!)
          : Priority.medium;

      return Task(
        title: parsed.title,
        courseCode: parsed.courseCode,
        taskType: parsed.taskType,
        deadline:
            parsed.deadline ?? DateTime.now().add(const Duration(days: 7)),
        status: TaskStatus.notStarted,
        priority: priority,
        details: parsed.details,
        createdAt: DateTime.now(),
      );
    }).toList();
  }

  /// Validate if text contains parseable content
  bool canParseText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    // Check if it has any meaningful content
    return trimmed.length > 5;
  }

  /// Get supported task types
  List<String> getSupportedTaskTypes() {
    return [
      'Assignment',
      'Quiz',
      'Exam',
      'Project',
      'Reporting',
      'Thesis',
      'Presentation',
      'Activity',
      'Exercise',
      'Homework',
      'Lab',
      'Reading',
      'Review',
      'Task',
    ];
  }
}
