import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_chip.dart' as custom;
import 'parse_text_screen.dart';
import 'task_detail_screen.dart';
import 'analytics_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(filteredTasksProvider);
    final filterState = ref.watch(taskFilterProvider);
    final statisticsAsync = ref.watch(taskStatisticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(allTasksProvider);
          ref.invalidate(taskStatisticsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Quick stats
            statisticsAsync.when(
              data: (stats) => QuickStatRow(
                total: stats['total'] ?? 0,
                completed: stats['completed'] ?? 0,
                inProgress: stats['inProgress'] ?? 0,
                overdue: 0, // Will be calculated separately
              ),
              loading: () => const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 20),

            // Filter chips
            _buildFilterChips(context, ref, filterState),
            const SizedBox(height: 16),

            // Task list
            tasksAsync.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return _buildEmptyState(context);
                }
                return Column(
                  children: tasks
                      .map(
                        (task) => TaskCard(
                          task: task,
                          onTap: () => _navigateToDetail(context, task),
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'Error loading tasks: $error',
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToParseScreen(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  Widget _buildFilterChips(
    BuildContext context,
    WidgetRef ref,
    TaskFilterState filterState,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          custom.FilterChip(
            label: 'All',
            isSelected: filterState.filter == TaskFilter.all,
            onTap: () => ref.read(taskFilterProvider.notifier).state =
                filterState.copyWith(filter: TaskFilter.all),
          ),
          const SizedBox(width: 8),
          custom.FilterChip(
            label: 'Not Started',
            isSelected: filterState.filter == TaskFilter.notStarted,
            onTap: () => ref.read(taskFilterProvider.notifier).state =
                filterState.copyWith(filter: TaskFilter.notStarted),
          ),
          const SizedBox(width: 8),
          custom.FilterChip(
            label: 'In Progress',
            isSelected: filterState.filter == TaskFilter.inProgress,
            onTap: () => ref.read(taskFilterProvider.notifier).state =
                filterState.copyWith(filter: TaskFilter.inProgress),
          ),
          const SizedBox(width: 8),
          custom.FilterChip(
            label: 'Completed',
            isSelected: filterState.filter == TaskFilter.completed,
            onTap: () => ref.read(taskFilterProvider.notifier).state =
                filterState.copyWith(filter: TaskFilter.completed),
          ),
          const SizedBox(width: 8),
          custom.FilterChip(
            label: 'Due Today',
            icon: Icons.today,
            isSelected: filterState.filter == TaskFilter.dueToday,
            onTap: () => ref.read(taskFilterProvider.notifier).state =
                filterState.copyWith(filter: TaskFilter.dueToday),
          ),
          const SizedBox(width: 8),
          custom.FilterChip(
            label: 'Overdue',
            icon: Icons.warning_amber,
            isSelected: filterState.filter == TaskFilter.overdue,
            onTap: () => ref.read(taskFilterProvider.notifier).state =
                filterState.copyWith(filter: TaskFilter.overdue),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_outlined, size: 80, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              AppStrings.noTasks,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.noTasksDescription,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textHint),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );
  }

  void _navigateToParseScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ParseTextScreen()),
    );
  }
}
