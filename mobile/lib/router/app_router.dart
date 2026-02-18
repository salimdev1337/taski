import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/pages/auth_page.dart';
import '../features/calendar/presentation/calendar_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/search/presentation/search_page.dart';
import '../features/splash/presentation/splash_page.dart';
import '../features/tasks/domain/entities/task.dart';
import '../features/tasks/presentation/pages/home_page.dart';
import '../features/tasks/presentation/pages/task_detail_page.dart';
import '../core/theme/app_colors.dart';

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

        // Shell with bottom nav
        ShellRoute(
          builder: (context, state, child) =>
              ScaffoldWithNav(child: child),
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
            final task = state.extra as Task;
            return TaskDetailPage(task: task);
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

class ScaffoldWithNav extends StatefulWidget {
  final Widget child;
  const ScaffoldWithNav({super.key, required this.child});

  @override
  State<ScaffoldWithNav> createState() => _ScaffoldWithNavState();
}

class _ScaffoldWithNavState extends State<ScaffoldWithNav> {
  int _currentIndex = 0;

  static const _routes = ['/home', '/search', '/calendar', '/profile'];

  void _onDestinationSelected(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onDestinationSelected,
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
