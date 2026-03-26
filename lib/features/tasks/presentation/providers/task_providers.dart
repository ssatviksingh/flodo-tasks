import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';

final taskListProvider = FutureProvider<List<TaskModel>>((ref) async {
  final repoAsync = ref.watch(taskRepositoryProvider);
  return repoAsync.maybeWhen(
    data: (repo) => repo.getAllTasks(),
    orElse: () => [],
  );
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final statusFilterProvider = StateProvider<String?>((ref) => null);

final filteredTasksProvider = Provider<AsyncValue<List<TaskModel>>>((ref) {
  final tasksAsync = ref.watch(taskListProvider);
  final searchQuery = ref.watch(searchQueryProvider);
  final statusFilter = ref.watch(statusFilterProvider);
  return tasksAsync.whenData((tasks) {
    var filtered = tasks;
    if (statusFilter != null) {
      filtered = filtered.where((t) => t.status == statusFilter).toList();
    }
    if (searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
              (t) => t.title.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
    return filtered;
  });
});

final taskFormLoadingProvider = StateProvider<bool>((ref) => false);

final blockedTaskIdsProvider = Provider<AsyncValue<Set<String>>>((ref) {
  final tasksAsync = ref.watch(taskListProvider);
  return tasksAsync.whenData((tasks) {
    final taskMap = {for (final t in tasks) t.id: t};
    final blocked = <String>{};
    for (final task in tasks) {
      if (task.blockedByTaskId != null) {
        final blocker = taskMap[task.blockedByTaskId];
        if (blocker != null && !blocker.isDone) {
          blocked.add(task.id);
        }
      }
    }
    return blocked;
  });
});
