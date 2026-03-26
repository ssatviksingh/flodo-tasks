import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/task_providers.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/filter_chip_bar.dart';
import '../widgets/task_card.dart';
import '../../../../core/theme/app_theme.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredAsync = ref.watch(filteredTasksProvider);
    final blockedAsync = ref.watch(blockedTaskIdsProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final Set<String> blockedIds = blockedAsync.maybeWhen(
      data: (ids) => ids,
      orElse: () => {},
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primaryAccent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Flodo Tasks',
              style: TextStyle(
                fontFamily: 'Syne',
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: SearchBarWidget(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: FilterChipBar(),
          ),
          Expanded(
            child: filteredAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryAccent,
                ),
              ),
              error: (e, s) => const Center(
                child: Text(
                  'Something went wrong',
                  style: TextStyle(
                    color: AppColors.error,
                  ),
                ),
              ),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.task_alt,
                          size: 64,
                          color: AppColors.textSecondary,
                        ).animate(onPlay: (c) => c.repeat()).scaleXY(
                              begin: 0.95,
                              end: 1.05,
                              duration: const Duration(milliseconds: 1000),
                            ),
                        const SizedBox(height: 16),
                        const Text(
                          'No tasks yet',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Text(
                          'Tap + to create your first task',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: TaskCard(
                        task: task,
                        searchQuery: searchQuery,
                        isBlocked: blockedIds.contains(task.id),
                        onEdit: () => context.go('/task/edit/${task.id}'),
                        onDelete: () => _deleteWithUndo(context, ref, task),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/task/create'),
        backgroundColor: AppColors.primaryAccent,
        tooltip: 'Add Task',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Future<void> _deleteWithUndo(
    BuildContext context,
    WidgetRef ref,
    TaskModel task,
  ) async {
    final repoAsync = ref.read(taskRepositoryProvider);
    repoAsync.whenData((repo) async {
      await repo.deleteTask(task.id);
      ref.invalidate(taskListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Task deleted'),
            duration: const Duration(seconds: 3),
            backgroundColor: AppColors.surface,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            action: SnackBarAction(
              label: 'Undo',
              textColor: AppColors.primaryAccent,
              onPressed: () {
                ref.read(taskRepositoryProvider).whenData((r) async {
                  await r.createTask(task);
                  ref.invalidate(taskListProvider);
                });
              },
            ),
          ),
        );
      }
    });
  }
}
