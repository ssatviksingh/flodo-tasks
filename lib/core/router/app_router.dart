import 'package:go_router/go_router.dart';
import '../../features/tasks/presentation/screens/task_list_screen.dart';
import '../../features/tasks/presentation/screens/task_form_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const TaskListScreen(),
    ),
    GoRoute(
      path: '/task/create',
      builder: (context, state) => const TaskFormScreen(),
    ),
    GoRoute(
      path: '/task/edit/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return TaskFormScreen(taskId: id);
      },
    ),
  ],
);
