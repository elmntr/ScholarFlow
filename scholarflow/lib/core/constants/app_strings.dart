class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'ScholarFlow';
  static const String appTagline = 'Smart Task Management for Students';

  // Navigation
  static const String home = 'Home';
  static const String tasks = 'Tasks';
  static const String analytics = 'Analytics';
  static const String settings = 'Settings';

  // Task Status
  static const String notStarted = 'Not Started';
  static const String inProgress = 'In Progress';
  static const String completed = 'Completed';

  // Priority
  static const String priorityLow = 'Low';
  static const String priorityMedium = 'Medium';
  static const String priorityHigh = 'High';
  static const String priorityUrgent = 'Urgent';

  // Task Types
  static const String assignment = 'Assignment';
  static const String quiz = 'Quiz';
  static const String project = 'Project';
  static const String exam = 'Exam';
  static const String reporting = 'Reporting';
  static const String thesis = 'Thesis';
  static const String task = 'Task';

  // Actions
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String parse = 'Parse';
  static const String preview = 'Preview';

  // Parse Screen
  static const String pasteAnnouncement =
      'Paste your class announcement here...';
  static const String parseText = 'Parse Text';
  static const String parsedTasks = 'Parsed Tasks';
  static const String noTasksFound = 'No tasks found in the text';
  static const String saveTasks = 'Save Tasks';

  // Task Detail
  static const String taskDetails = 'Task Details';
  static const String course = 'Course';
  static const String deadline = 'Deadline';
  static const String startDate = 'Start Date';
  static const String duration = 'Duration';
  static const String status = 'Status';
  static const String priority = 'Priority';
  static const String reminders = 'Reminders';
  static const String addReminder = 'Add Reminder';
  static const String requirements = 'Requirements';

  // Analytics
  static const String taskOverview = 'Task Overview';
  static const String tasksBySubject = 'Tasks by Subject';
  static const String completionRate = 'Completion Rate';
  static const String upcomingDeadlines = 'Upcoming Deadlines';
  static const String totalTasks = 'Total Tasks';
  static const String completedTasks = 'Completed';
  static const String pendingTasks = 'Pending';

  // Notifications
  static const String reminderTitle = 'Task Reminder';
  static const String deadlineApproaching = 'Deadline Approaching';
  static const String taskOverdue = 'Task Overdue';

  // Errors
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorParsingFailed =
      'Failed to parse the text. Please check the format.';
  static const String errorLoadingTasks = 'Failed to load tasks.';

  // Empty States
  static const String noTasks = 'No tasks yet';
  static const String noTasksDescription =
      'Tap the + button to add your first task';
  static const String noReminders = 'No reminders set';
}
