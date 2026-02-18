import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/di/injection.dart';
import '../core/theme/app_colors.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/pages/auth_page.dart';
import '../features/calendar/presentation/calendar_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/search/presentation/search_page.dart';
import '../features/splash/presentation/splash_page.dart';
import '../features/tasks/presentation/bloc/tasks_bloc.dart';
import '../features/tasks/presentation/pages/home_page.dart';
import '../features/tasks/presentation/pages/task_detail_page.dart';

class AppRouter {
  static GoRouter create(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: _BlocListenable(authBloc),
      redirect: (context, state) {
        final authState = authBloc.state;
        final location = state.matchedLocation;

        // Never redirect on splash
        if (location == '/splash') return null;

        // Auth routes
        final isAuthRoute = location == '/auth';

        if (authState is AuthLoading || authState is AuthInitial) {
          return null;
        }

        if (authState is AuthUnauthenticated || authState is AuthError) {
          return isAuthRoute ? null : '/auth';
        }

        if (authState is AuthAuthenticated) {
          return isAuthRoute ? '/home' : null;
        }

        return null;
      },
      routes: [
        // Splash
        GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),

        // Auth (combined Login + Register)
        GoRoute(
          path: '/auth',
          builder: (_, state) {
            final tab = state.uri.queryParameters['tab'];
            return AuthPage(initialTab: tab);
          },
        ),

        // Shell with bottom nav — TasksBloc provided here so all tabs share it
        ShellRoute(
          builder: (context, state, child) => BlocProvider(
            create: (_) => TasksBloc(getIt(), getIt(), getIt(), getIt(), getIt())
              ..add(const TasksLoadRequested()),
            child: ScaffoldWithNav(child: child),
          ),
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomePage()),
            GoRoute(path: '/search', builder: (_, __) => const SearchPage()),
            GoRoute(
                path: '/calendar', builder: (_, __) => const CalendarPage()),
            GoRoute(
                path: '/profile', builder: (_, __) => const ProfilePage()),
          ],
        ),

        // Task detail (outside shell so it gets full screen)
        GoRoute(
          path: '/task/:id',
          builder: (_, state) {
            final taskId = state.pathParameters['id']!;
            return TaskDetailPage(taskId: taskId);
          },
        ),
      ],
    );
  }
}

class _BlocListenable extends ChangeNotifier {
  _BlocListenable(AuthBloc bloc) {
    bloc.stream.listen((_) => notifyListeners());
  }
}

// ---------------------------------------------------------------------------
// 4-tab scaffold with amber indicator
// ---------------------------------------------------------------------------

class ScaffoldWithNav extends StatelessWidget {
  final Widget child;
  const ScaffoldWithNav({super.key, required this.child});

  static const _routes = ['/home', '/search', '/calendar', '/profile'];

  void _onDestinationSelected(BuildContext context, int index) {
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _routes.indexWhere((r) => location.startsWith(r));
    final selectedIndex = index < 0 ? 0 : index;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => _onDestinationSelected(context, i),
        indicatorColor: AppColors.primary.withValues(alpha: 0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon:
                Icon(Icons.search_rounded, color: AppColors.primary),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded,
                color: AppColors.primary),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon:
                Icon(Icons.person_rounded, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
