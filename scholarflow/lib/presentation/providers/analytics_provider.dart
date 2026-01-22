import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/task.dart';
import 'task_provider.dart';

/// Analytics data class
class AnalyticsData {
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int notStartedTasks;
  final int overdueTasks;
  final double completionRate;
  final Map<String, int> tasksByCourse;
  final Map<String, int> tasksByType;
  final Map<String, int> priorityCounts;
  final Map<String, int> courseLoads;
  final List<Task> upcomingDeadlines;

  const AnalyticsData({
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.notStartedTasks,
    required this.overdueTasks,
    required this.completionRate,
    required this.tasksByCourse,
    required this.tasksByType,
    required this.priorityCounts,
    required this.courseLoads,
    required this.upcomingDeadlines,
  });
}

/// Analytics provider - now watches allTasksProvider for real-time updates
final analyticsProvider = Provider<AsyncValue<AnalyticsData>>((ref) {
  final tasksAsync = ref.watch(allTasksProvider);

  return tasksAsync.when(
    data: (allTasks) {
      // Count by status
      final completedTasks = allTasks
          .where((t) => t.status == TaskStatus.completed)
          .length;
      final inProgressTasks = allTasks
          .where((t) => t.status == TaskStatus.inProgress)
          .length;
      final notStartedTasks = allTasks
          .where((t) => t.status == TaskStatus.notStarted)
          .length;
      final overdueTasks = allTasks.where((t) => t.isOverdue).toList();

      // Calculate completion rate
      final completionRate = allTasks.isEmpty
          ? 0.0
          : (completedTasks / allTasks.length) * 100;

      // Count by course
      final tasksByCourse = <String, int>{};
      for (final task in allTasks) {
        tasksByCourse[task.courseCode] =
            (tasksByCourse[task.courseCode] ?? 0) + 1;
      }

      // Count by type
      final tasksByType = <String, int>{};
      for (final task in allTasks) {
        tasksByType[task.taskType] = (tasksByType[task.taskType] ?? 0) + 1;
      }

      // Count by priority
      final priorityCounts = <String, int>{
        'urgent': 0,
        'high': 0,
        'medium': 0,
        'low': 0,
      };
      for (final task in allTasks) {
        switch (task.priority) {
          case Priority.urgent:
            priorityCounts['urgent'] = (priorityCounts['urgent'] ?? 0) + 1;
            break;
          case Priority.high:
            priorityCounts['high'] = (priorityCounts['high'] ?? 0) + 1;
            break;
          case Priority.medium:
            priorityCounts['medium'] = (priorityCounts['medium'] ?? 0) + 1;
            break;
          case Priority.low:
            priorityCounts['low'] = (priorityCounts['low'] ?? 0) + 1;
            break;
        }
      }

      // Course loads (tasks per course)
      final courseLoads = <String, int>{};
      for (final task in allTasks) {
        if (task.courseCode.isNotEmpty) {
          courseLoads[task.courseCode] =
              (courseLoads[task.courseCode] ?? 0) + 1;
        }
      }

      // Upcoming deadlines (next 7 days)
      final now = DateTime.now();
      final nextWeek = now.add(const Duration(days: 7));
      final upcomingDeadlines =
          allTasks
              .where(
                (t) =>
                    t.status != TaskStatus.completed &&
                    t.deadline.isAfter(now) &&
                    t.deadline.isBefore(nextWeek),
              )
              .toList()
            ..sort((a, b) => a.deadline.compareTo(b.deadline));

      return AsyncData(
        AnalyticsData(
          totalTasks: allTasks.length,
          completedTasks: completedTasks,
          inProgressTasks: inProgressTasks,
          notStartedTasks: notStartedTasks,
          overdueTasks: overdueTasks.length,
          completionRate: completionRate,
          tasksByCourse: tasksByCourse,
          tasksByType: tasksByType,
          priorityCounts: priorityCounts,
          courseLoads: courseLoads,
          upcomingDeadlines: upcomingDeadlines,
        ),
      );
    },
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

/// Weekly completion data for charts
class WeeklyCompletionData {
  final String dayName;
  final int completed;
  final int added;

  const WeeklyCompletionData({
    required this.dayName,
    required this.completed,
    required this.added,
  });
}

/// Weekly completion provider - watches allTasksProvider for real-time updates
final weeklyCompletionProvider =
    Provider<AsyncValue<List<WeeklyCompletionData>>>((ref) {
      final tasksAsync = ref.watch(allTasksProvider);

      return tasksAsync.when(
        data: (allTasks) {
          final now = DateTime.now();
          final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          final data = <WeeklyCompletionData>[];

          for (var i = 6; i >= 0; i--) {
            final date = now.subtract(Duration(days: i));
            final dayStart = DateTime(date.year, date.month, date.day);
            final dayEnd = dayStart.add(const Duration(days: 1));

            final completedOnDay = allTasks
                .where(
                  (t) =>
                      t.completedAt != null &&
                      t.completedAt!.isAfter(dayStart) &&
                      t.completedAt!.isBefore(dayEnd),
                )
                .length;

            final addedOnDay = allTasks
                .where(
                  (t) =>
                      t.createdAt.isAfter(dayStart) &&
                      t.createdAt.isBefore(dayEnd),
                )
                .length;

            data.add(
              WeeklyCompletionData(
                dayName: weekDays[date.weekday - 1],
                completed: completedOnDay,
                added: addedOnDay,
              ),
            );
          }

          return AsyncData(data);
        },
        loading: () => const AsyncLoading(),
        error: (e, st) => AsyncError(e, st),
      );
    });
