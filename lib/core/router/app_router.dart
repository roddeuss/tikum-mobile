import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/explore/presentation/screens/explore_screen.dart';
import '../../features/groups/presentation/screens/groups_screen.dart';
import '../../features/groups/presentation/screens/create_group_screen.dart';
import '../../features/groups/presentation/screens/group_detail_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_settings_screen.dart';

class EditProfileArgs {
  final String fullName;
  final String? city;
  final String? bio;
  const EditProfileArgs({required this.fullName, this.city, this.bio});
}

final _shellNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) async {
      final sp = await SharedPreferences.getInstance();
      if (!(sp.getBool('onboarding_seen') ?? false) && state.matchedLocation != '/onboarding') {
        return '/onboarding';
      }
      final auth = ['/login', '/register', '/forgot-password', '/onboarding'];
      if (!authState.isAuthenticated && !auth.contains(state.matchedLocation)) return '/login';
      if (authState.isAuthenticated && auth.contains(state.matchedLocation) && state.matchedLocation != '/onboarding') return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (_, __, child) => _ShellScreen(child: child),
        routes: [
          GoRoute(path: '/home', pageBuilder: (_, __) => const NoTransitionPage(child: HomeScreen())),
          GoRoute(path: '/explore', pageBuilder: (_, __) => const NoTransitionPage(child: ExploreScreen())),
          GoRoute(path: '/groups', pageBuilder: (_, __) => const NoTransitionPage(child: GroupsScreen()), routes: [
            GoRoute(path: 'create', builder: (_, __) => const CreateGroupScreen()),
            GoRoute(path: ':id', builder: (_, state) => GroupDetailScreen(groupId: state.pathParameters['id']!), routes: [
              GoRoute(path: 'chat', builder: (_, state) { final id = state.pathParameters['id']!; return ChatScreen(groupId: id, groupTitle: state.extra as String? ?? 'Chat'); }),
            ]),
          ]),
          GoRoute(path: '/profile', pageBuilder: (_, __) => const NoTransitionPage(child: ProfileScreen()), routes: [
            GoRoute(path: 'edit', builder: (_, state) { final a = state.extra as EditProfileArgs; return EditProfileScreen(fullName: a.fullName, city: a.city, bio: a.bio); }),
            GoRoute(path: 'settings', builder: (_, __) => const ProfileSettingsScreen()),
          ]),
        ],
      ),
    ],
  );
});

class _ShellScreen extends StatelessWidget {
  final Widget child;
  const _ShellScreen({required this.child});
  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    int idx;
    if (loc.startsWith('/profile')) idx = 3;
    else if (loc.startsWith('/groups')) idx = 2;
    else if (loc.startsWith('/explore')) idx = 1;
    else idx = 0;
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(currentIndex: idx, onTap: (i) { final r = ['/home','/explore','/groups','/profile']; if (i != idx) context.go(r[i]); }, items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'Explore'),
        BottomNavigationBarItem(icon: Icon(Icons.groups_outlined), activeIcon: Icon(Icons.groups), label: 'Chat'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
      ]),
    );
  }
}
