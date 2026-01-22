import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/task.dart';
import '../../data/repositories/task_repository.dart';
import '../../services/notification_service.dart';
import 'providers.dart';

/// Task filter options
enum TaskFilter {
  all,
  notStarted,
  inProgress,
  completed,
  overdue,
  dueToday,
  dueThisWeek,
}

/// Task sort options
enum TaskSort { deadline, priority, course, createdAt }

/// Task filter state
class TaskFilterState {
  final TaskFilter filter;
  final TaskSort sort;
  final String? courseFilter;
  final bool ascending;

  const TaskFilterState({
    this.filter = TaskFilter.all,
    this.sort = TaskSort.deadline,
    this.courseFilter,
    this.ascending = true,
  });

  TaskFilterState copyWith({
    TaskFilter? filter,
    TaskSort? sort,
    String? courseFilter,
    bool? ascending,
  }) {
    return TaskFilterState(
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      courseFilter: courseFilter ?? this.courseFilter,
      ascending: ascending ?? this.ascending,
    );
  }
}

/// Task filter provider
final taskFilterProvider = StateProvider<TaskFilterState>((ref) {
  return const TaskFilterState();
});

/// All tasks provider
final allTasksProvider = FutureProvider<List<Task>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getAllTasks();
});

/// Tasks stream provider
final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.watchAllTasks();
});

/// Filtered tasks provider
final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final tasksAsync = ref.watch(allTasksProvider);
  final filterState = ref.watch(taskFilterProvider);

  return tasksAsync.when(
    data: (tasks) {
      var filtered = _filterTasks(tasks, filterState.filter);

      // Apply course filter
      if (filterState.courseFilter != null) {
        filtered = filtered
            .where((t) => t.courseCode == filterState.courseFilter)
            .toList();
      }

      // Apply sorting
      filtered = _sortTasks(filtered, filterState.sort, filterState.ascending);

      return AsyncData(filtered);
    },
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

/// Filter tasks based on filter type
List<Task> _filterTasks(List<Task> tasks, TaskFilter filter) {
  switch (filter) {
    case TaskFilter.all:
      return tasks;
    case TaskFilter.notStarted:
      return tasks.where((t) => t.status == TaskStatus.notStarted).toList();
    case TaskFilter.inProgress:
      return tasks.where((t) => t.status == TaskStatus.inProgress).toList();
    case TaskFilter.completed:
      return tasks.where((t) => t.status == TaskStatus.completed).toList();
    case TaskFilter.overdue:
      return tasks.where((t) => t.isOverdue).toList();
    case TaskFilter.dueToday:
      return tasks.where((t) => t.isDueToday).toList();
    case TaskFilter.dueThisWeek:
      return tasks.where((t) => t.isDueThisWeek).toList();
  }
}

/// Sort tasks based on sort type
List<Task> _sortTasks(List<Task> tasks, TaskSort sort, bool ascending) {
  final sorted = List<Task>.from(tasks);

  sorted.sort((a, b) {
    int result;
    switch (sort) {
      case TaskSort.deadline:
        result = a.deadline.compareTo(b.deadline);
        break;
      case TaskSort.priority:
        result = b.priority.index.compareTo(a.priority.index);
        break;
      case TaskSort.course:
        result = a.courseCode.compareTo(b.courseCode);
        break;
      case TaskSort.createdAt:
        result = b.createdAt.compareTo(a.createdAt);
        break;
    }
    return ascending ? result : -result;
  });

  return sorted;
}

/// Upcoming tasks provider (next 7 days)
final upcomingTasksProvider = FutureProvider<List<Task>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getUpcomingTasks(days: 7);
});

/// Overdue tasks provider
final overdueTasksProvider = FutureProvider<List<Task>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getOverdueTasks();
});

/// Task statistics provider - watches allTasksProvider for real-time updates
final taskStatisticsProvider = Provider<AsyncValue<Map<String, int>>>((ref) {
  final tasksAsync = ref.watch(allTasksProvider);

  return tasksAsync.when(
    data: (tasks) {
      final stats = <String, int>{
        'total': tasks.length,
        'notStarted': tasks
            .where((t) => t.status == TaskStatus.notStarted)
            .length,
        'inProgress': tasks
            .where((t) => t.status == TaskStatus.inProgress)
            .length,
        'completed': tasks
            .where((t) => t.status == TaskStatus.completed)
            .length,
        'overdue': tasks.where((t) => t.isOverdue).length,
      };
      return AsyncData(stats);
    },
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

/// Tasks by course provider
final tasksByCourseProvider = FutureProvider<Map<String, List<Task>>>((
  ref,
) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getTasksGroupedByCourse();
});

/// Available courses provider
final availableCoursesProvider = FutureProvider<List<String>>((ref) async {
  final tasksByCourse = await ref.watch(tasksByCourseProvider.future);
  return tasksByCourse.keys.toList()..sort();
});

/// Task notifier for mutations
class TaskNotifier extends StateNotifier<AsyncValue<void>> {
  final TaskRepository _repository;
  final NotificationService _notificationService;
  final Ref _ref;

  TaskNotifier(this._repository, this._notificationService, this._ref)
    : super(const AsyncData(null));

  Future<int> addTask(Task task) async {
    state = const AsyncLoading();
    try {
      final id = await _repository.insertTask(task);

      // Schedule notifications for the task
      final savedTask = task.copyWith(id: id);
      await _scheduleTaskNotifications(savedTask);

      _ref.invalidate(allTasksProvider);
      state = const AsyncData(null);
      return id;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> updateTask(Task task) async {
    state = const AsyncLoading();
    try {
      await _repository.updateTask(task);

      // Cancel old notifications and schedule new ones
      if (task.id != null) {
        await _notificationService.cancelTaskNotifications(task.id!);
        if (task.status != TaskStatus.completed) {
          await _scheduleTaskNotifications(task);
        }
      }

      _ref.invalidate(allTasksProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> updateTaskStatus(int id, TaskStatus status) async {
    state = const AsyncLoading();
    try {
      await _repository.updateTaskStatus(id, status);

      // Cancel notifications if task is completed
      if (status == TaskStatus.completed) {
        await _notificationService.cancelTaskNotifications(id);
      }

      _ref.invalidate(allTasksProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> deleteTask(int id) async {
    state = const AsyncLoading();
    try {
      await _notificationService.cancelTaskNotifications(id);
      await _repository.deleteTask(id);
      _ref.invalidate(allTasksProvider);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Schedule notifications for a task
  Future<void> _scheduleTaskNotifications(Task task) async {
    if (task.id == null || task.status == TaskStatus.completed) return;

    final now = DateTime.now();
    final deadline = task.deadline;

    // Schedule 1 day before reminder
    final oneDayBefore = deadline.subtract(const Duration(days: 1));
    if (oneDayBefore.isAfter(now)) {
      await _notificationService.scheduleReminder(
        id: task.id! * 10 + 1,
        title: '📚 Reminder: ${task.title}',
        body: '${task.courseCode} - Due tomorrow!',
        scheduledTime: oneDayBefore,
        payload: task.id.toString(),
      );
    }

    // Schedule 2 hours before reminder
    final twoHoursBefore = deadline.subtract(const Duration(hours: 2));
    if (twoHoursBefore.isAfter(now)) {
      await _notificationService.scheduleReminder(
        id: task.id! * 10 + 2,
        title: '⏰ ${task.title}',
        body: '${task.courseCode} - Due in 2 hours!',
        scheduledTime: twoHoursBefore,
        payload: task.id.toString(),
      );
    }

    // Schedule 1 hour before deadline alert
    final oneHourBefore = deadline.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(now)) {
      await _notificationService.scheduleReminder(
        id: task.id! * 10 + 3,
        title: '⚠️ Deadline Approaching!',
        body: '${task.title} is due in 1 hour!',
        scheduledTime: oneHourBefore,
        payload: task.id.toString(),
      );
    }
  }
}

/// Task notifier provider
final taskNotifierProvider =
    StateNotifierProvider<TaskNotifier, AsyncValue<void>>((ref) {
      final repository = ref.watch(taskRepositoryProvider);
      final notificationService = ref.watch(notificationServiceProvider);
      return TaskNotifier(repository, notificationService, ref);
    });
