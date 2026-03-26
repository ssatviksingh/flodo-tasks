import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/tasks/presentation/providers/draft_provider.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize drafts on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(draftLoaderProvider.future);
    });

    return MaterialApp.router(
      title: 'Flodo Tasks',
      theme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
