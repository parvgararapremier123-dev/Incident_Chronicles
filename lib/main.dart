import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/database/database_provider.dart';
import 'shared/theme/app_theme.dart';
import 'shared/widgets/glass.dart';
import 'features/seasons/presentation/season_selector_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/leaderboard/presentation/leaderboard_screen.dart';
import 'features/incidents/presentation/incident_dashboard_screen.dart';
import 'features/incidents/presentation/role_selection_screen.dart';
import 'features/incidents/presentation/post_mortem_screen.dart';
import 'features/incidents/domain/post_mortem_generator.dart';
import 'features/logs/presentation/log_viewer_screen.dart';
import 'features/logs/presentation/trace_visualizer_screen.dart';
import 'features/hypothesis/presentation/hypothesis_flow_screen.dart';
import 'features/hypothesis/presentation/outcome_screen.dart';
import 'features/hypothesis/domain/outcome_engine.dart';

// Logger for debugging runtime provider issues
class AppProviderObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (newValue is AsyncError) {
      debugPrint('Provider Error: ${provider.name ?? provider.runtimeType}');
      debugPrint('Error: ${newValue.error}');
      debugPrint('Stack: ${newValue.stackTrace}');
    }
  }
}

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    runApp(
      ProviderScope(
        observers: [AppProviderObserver()],
        child: const IncidentChroniclesApp(),
      ),
    );
  } catch (e, stack) {
    debugPrint('Critical Main Failure: $e');
    debugPrint('$stack');
    // Fallback app to show the fatal error if main itself crashes
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SelectableText('Fatal Crash: $e\n\n$stack'),
        ),
      ),
    ));
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => Scaffold(
    body: Center(child: Text('Navigation Error: ${state.error}')),
  ),
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const SeasonSelectorScreen();
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (BuildContext context, GoRouterState state) {
        return const ProfileScreen();
      },
    ),
    GoRoute(
      path: '/leaderboard',
      builder: (BuildContext context, GoRouterState state) {
        return const LeaderboardScreen();
      },
    ),
    GoRoute(
      path: '/incident/:id/role',
      builder: (BuildContext context, GoRouterState state) {
        final id = state.pathParameters['id'] ?? 'unknown';
        return RoleSelectionScreen(incidentId: id);
      },
    ),
    GoRoute(
      path: '/incident/:id',
      builder: (BuildContext context, GoRouterState state) {
        final id = state.pathParameters['id'] ?? 'unknown';
        return IncidentDashboardScreen(
          incidentId: id,
          title: 'Incident $id',
        );
      },
    ),
    GoRoute(
      path: '/incident/:id/logs',
      builder: (BuildContext context, GoRouterState state) {
        final id = state.pathParameters['id'] ?? 'unknown';
        final logId = state.uri.queryParameters['logId'];
        return LogViewerScreen(incidentId: id, initialLogId: logId);
      },
    ),
    GoRoute(
      path: '/incident/:id/hypothesis',
      builder: (BuildContext context, GoRouterState state) {
        final id = state.pathParameters['id'] ?? 'unknown';
        return HypothesisFlowScreen(incidentId: id);
      },
    ),
    GoRoute(
      path: '/incident/:id/trace/:correlationId',
      builder: (BuildContext context, GoRouterState state) {
        final id = state.pathParameters['id'] ?? 'unknown';
        final correlationId = state.pathParameters['correlationId'] ?? 'unknown';
        return TraceVisualizerScreen(
          incidentId: id,
          correlationId: correlationId,
        );
      },
    ),
    GoRoute(
      path: '/outcome',
      builder: (BuildContext context, GoRouterState state) {
        final result = state.extra;
        if (result is OutcomeResult) {
          return OutcomeScreen(result: result);
        }
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Invalid Outcome Data'),
                ElevatedButton(onPressed: () => context.go('/'), child: const Text('Back to Home')),
              ],
            ),
          ),
        );
      },
    ),
    GoRoute(
      path: '/post-mortem',
      builder: (BuildContext context, GoRouterState state) {
        final report = state.extra;
        if (report is PostMortemReport) {
          return PostMortemScreen(report: report);
        }
        return const Scaffold(body: Center(child: Text('Invalid Report Data')));
      },
    ),
  ],
);

class IncidentChroniclesApp extends ConsumerWidget {
  const IncidentChroniclesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbAsync = ref.watch(databaseProvider);

    return dbAsync.when(
      data: (db) {
        return MaterialApp.router(
          title: 'Incident Chronicles',
          theme: AppTheme.darkTheme,
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          // Ambient frosted-glass backdrop behind every route.
          builder: (context, child) => GlassBackground(child: child ?? const SizedBox.shrink()),
        );
      },
      loading: () => MaterialApp(
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (err, stack) => MaterialApp(
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  const Text(
                    'DATABASE ERROR',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    err.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(databaseProvider);
                    },
                    child: const Text('RETRY INITIALIZATION'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
