import 'date_parser.dart';

/// Result of parsing a single task from text
class ParsedTask {
  final String title;
  final String courseCode;
  final String taskType;
  final DateTime? deadline;
  final String details;
  final List<String> requirements;

  const ParsedTask({
    required this.title,
    required this.courseCode,
    required this.taskType,
    this.deadline,
    required this.details,
    required this.requirements,
  });

  @override
  String toString() {
    return 'ParsedTask(title: $title, course: $courseCode, type: $taskType, deadline: $deadline)';
  }
}

class TextParser {
  TextParser._();

  // Course code patterns (e.g., THS101, SE102, CS101, MATH201)
  static final _coursePattern = RegExp(r'\b([A-Z]{2,4}\s?\d{2,3}[A-Z]?)\b');

  // Deadline patterns
  static final _deadlinePattern = RegExp(
    r'(?:DUE|DEADLINE|Due|Submit(?:ted)?(?:\s+by)?|Pass(?:ing)?(?:\s+on)?)[:\s]+(.+?)(?:\n|$)',
    caseSensitive: false,
  );

  // Task type keywords
  static const _taskTypes = {
    'ASSIGNMENT': 'Assignment',
    'QUIZ': 'Quiz',
    'EXAM': 'Exam',
    'PROJECT': 'Project',
    'REPORT': 'Reporting',
    'REPORTING': 'Reporting',
    'THESIS': 'Thesis',
    'PRESENTATION': 'Presentation',
    'ACTIVITY': 'Activity',
    'EXERCISE': 'Exercise',
    'HOMEWORK': 'Homework',
    'LAB': 'Lab',
    'LABORATORY': 'Lab',
    'READING': 'Reading',
    'REVIEW': 'Review',
  };

  /// Parse raw text and extract structured tasks
  static List<ParsedTask> parseText(String rawText) {
    final tasks = <ParsedTask>[];
    final lines = rawText.split('\n');

    String? currentCourse;
    String currentTitle = '';
    String currentDetails = '';
    List<String> currentRequirements = [];
    DateTime? currentDeadline;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      // Check for course code at the start of a line
      final courseMatch = _coursePattern.firstMatch(line);

      // If we find a new course code at the start of a line, it might be a new task
      if (courseMatch != null && line.startsWith(courseMatch.group(0)!)) {
        // Save previous task if exists
        if (currentCourse != null && currentTitle.isNotEmpty) {
          tasks.add(
            _createParsedTask(
              currentCourse,
              currentTitle,
              currentDetails,
              currentDeadline,
              currentRequirements,
            ),
          );
        }

        // Start new task
        currentCourse = courseMatch.group(1)!.replaceAll(' ', '');

        // Extract title - text after course code, possibly after bullet
        final afterCourse = line.substring(courseMatch.end).trim();
        final bulletMatch = RegExp(r'^[•\-*]\s*').firstMatch(afterCourse);
        currentTitle = bulletMatch != null
            ? afterCourse.substring(bulletMatch.end).trim()
            : afterCourse;

        currentDetails = '';
        currentRequirements = [];
        currentDeadline = null;
        continue;
      }

      // Check for deadline in the line
      final deadlineMatch = _deadlinePattern.firstMatch(line);
      if (deadlineMatch != null) {
        final deadlineText = deadlineMatch.group(1)!.trim();
        currentDeadline = DateParser.parseDate(deadlineText);
        currentDetails += '$line\n';
        continue;
      }

      // Check for bullet points (requirements/details)
      if (RegExp(r'^[•\-*]\s+').hasMatch(line)) {
        final requirement = line.replaceFirst(RegExp(r'^[•\-*]\s+'), '').trim();
        currentRequirements.add(requirement);
        currentDetails += '$line\n';
        continue;
      }

      // Check for numbered items
      if (RegExp(r'^\d+[.)]\s+').hasMatch(line)) {
        final requirement = line
            .replaceFirst(RegExp(r'^\d+[.)]\s+'), '')
            .trim();
        currentRequirements.add(requirement);
        currentDetails += '$line\n';
        continue;
      }

      // Add to details if we're in a task context
      if (currentCourse != null) {
        currentDetails += '$line\n';
      }
    }

    // Don't forget the last task
    if (currentCourse != null && currentTitle.isNotEmpty) {
      tasks.add(
        _createParsedTask(
          currentCourse,
          currentTitle,
          currentDetails,
          currentDeadline,
          currentRequirements,
        ),
      );
    }

    // If no structured tasks found, try alternative parsing
    if (tasks.isEmpty) {
      return _parseUnstructuredText(rawText);
    }

    return tasks;
  }

  /// Create a ParsedTask object
  static ParsedTask _createParsedTask(
    String courseCode,
    String title,
    String details,
    DateTime? deadline,
    List<String> requirements,
  ) {
    return ParsedTask(
      title: title.isNotEmpty ? title : 'Untitled Task',
      courseCode: courseCode,
      taskType: _extractTaskType(title + details),
      deadline: deadline ?? DateTime.now().add(const Duration(days: 7)),
      details: details.trim(),
      requirements: requirements,
    );
  }

  /// Extract task type from text
  static String _extractTaskType(String text) {
    final upperText = text.toUpperCase();

    for (final entry in _taskTypes.entries) {
      if (upperText.contains(entry.key)) {
        return entry.value;
      }
    }

    return 'Task';
  }

  /// Alternative parsing for unstructured text
  static List<ParsedTask> _parseUnstructuredText(String rawText) {
    final tasks = <ParsedTask>[];

    // Try to find any course codes in the text
    final courseMatches = _coursePattern.allMatches(rawText);
    final courseSet = <String>{};

    for (final match in courseMatches) {
      courseSet.add(match.group(1)!.replaceAll(' ', ''));
    }

    if (courseSet.isEmpty) {
      // No course codes found - create a single task from the entire text
      final deadlineMatch = _deadlinePattern.firstMatch(rawText);
      DateTime? deadline;
      if (deadlineMatch != null) {
        deadline = DateParser.parseDate(deadlineMatch.group(1)!);
      }

      // Try to extract a title from the first non-empty line
      final firstLine = rawText
          .split('\n')
          .map((l) => l.trim())
          .firstWhere((l) => l.isNotEmpty, orElse: () => 'New Task');

      tasks.add(
        ParsedTask(
          title: firstLine.length > 50
              ? '${firstLine.substring(0, 47)}...'
              : firstLine,
          courseCode: 'MISC',
          taskType: _extractTaskType(rawText),
          deadline: deadline ?? DateTime.now().add(const Duration(days: 7)),
          details: rawText.trim(),
          requirements: _extractBulletPoints(rawText),
        ),
      );
    } else {
      // Create tasks for each course found
      for (final course in courseSet) {
        final deadlineMatch = _deadlinePattern.firstMatch(rawText);
        DateTime? deadline;
        if (deadlineMatch != null) {
          deadline = DateParser.parseDate(deadlineMatch.group(1)!);
        }

        tasks.add(
          ParsedTask(
            title: 'Task for $course',
            courseCode: course,
            taskType: _extractTaskType(rawText),
            deadline: deadline ?? DateTime.now().add(const Duration(days: 7)),
            details: rawText.trim(),
            requirements: _extractBulletPoints(rawText),
          ),
        );
      }
    }

    return tasks;
  }

  /// Extract bullet points from text
  static List<String> _extractBulletPoints(String text) {
    final bullets = <String>[];
    final lines = text.split('\n');

    for (final line in lines) {
      final trimmed = line.trim();
      if (RegExp(r'^[•\-*]\s+').hasMatch(trimmed)) {
        bullets.add(trimmed.replaceFirst(RegExp(r'^[•\-*]\s+'), ''));
      } else if (RegExp(r'^\d+[.)]\s+').hasMatch(trimmed)) {
        bullets.add(trimmed.replaceFirst(RegExp(r'^\d+[.)]\s+'), ''));
      }
    }

    return bullets;
  }
}
