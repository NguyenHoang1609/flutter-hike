import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/hike/hike_home_screen.dart';
import '../features/observation/observation_screen.dart';
import '../features/search/search_screen.dart';
import '../features/auth/auth_screen.dart';
import '../features/admin/admin_screen.dart';
import '../core/session/auth_provider.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return _BottomNavScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HikeHomeScreen()),
          ),
          GoRoute(
            path: '/search',
            name: 'search',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SearchScreen()),
          ),
          GoRoute(
            path: '/observations',
            name: 'observations',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ObservationScreen()),
          ),
          GoRoute(
            path: '/auth',
            name: 'auth',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AuthScreen()),
          ),
          GoRoute(
            path: '/admin',
            name: 'admin',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: AdminScreen()),
          ),
        ],
      ),
    ],
  );
});

class _BottomNavScaffold extends ConsumerStatefulWidget {
  const _BottomNavScaffold({required this.child});
  final Widget child;

  @override
  ConsumerState<_BottomNavScaffold> createState() => _BottomNavScaffoldState();
}

class _BottomNavScaffoldState extends ConsumerState<_BottomNavScaffold> {
  int _currentIndexFromLocation(bool isAdmin, BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith('/home')) return 0;
    if (loc.startsWith('/observations')) return 1;
    if (loc.startsWith('/search')) return 2;
    if (loc.startsWith('/auth')) return 3;
    if (isAdmin && loc.startsWith('/admin')) return 4;
    return 0;
  }

  void _onTap(int index, GoRouter router, bool isAdmin) {
    switch (index) {
      case 0:
        router.go('/home');
        break;
      case 1:
        router.go('/observations');
        break;
      case 2:
        router.go('/search');
        break;
      case 3:
        router.go('/auth');
        break;
      case 4:
        if (isAdmin) router.go('/admin');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    final authState = ref.watch(authStateProvider);
    final isAdmin = authState.value?.role == 'admin';

    final selectedIndex = _currentIndexFromLocation(isAdmin, context);

    return Scaffold(
      body: SafeArea(child: widget.child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => _onTap(i, router, isAdmin),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          const NavigationDestination(
            icon: Icon(Icons.visibility_outlined),
            label: 'Observations',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(authState.value == null ? Icons.login : Icons.logout),
            label: authState.value == null ? 'Login' : 'Logout',
          ),
          if (isAdmin)
            const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings),
              label: 'Admin',
            ),
        ],
      ),
    );
  }
}
