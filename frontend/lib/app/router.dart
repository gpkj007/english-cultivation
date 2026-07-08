import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/auth_provider.dart';
import '../feature/auth/pages/login_page.dart';
import '../feature/auth/pages/register_page.dart';
import '../feature/character/pages/character_list_page.dart';
import '../feature/character/pages/character_create_page.dart';
import '../feature/character/pages/character_info_page.dart';
import '../feature/practice/pages/practice_dashboard_page.dart';
import '../feature/practice/pages/vocab_practice_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      if (authState.status == AuthStatus.uninitialized || authState.status == AuthStatus.loading) return null;
      final loggedIn = authState.status == AuthStatus.authenticated;
      final loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/register';
      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/characters';
      return null;
    },
    routes: [
      GoRoute(path: '/login', name: 'login', builder: (_, _) => const LoginPage()),
      GoRoute(path: '/register', name: 'register', builder: (_, _) => const RegisterPage()),
      GoRoute(path: '/characters', name: 'characters', builder: (_, _) => const CharacterListPage()),
      GoRoute(path: '/characters/create', name: 'character-create', builder: (_, _) => const CharacterCreatePage()),
      GoRoute(path: '/characters/info', name: 'character-info', builder: (_, _) => const CharacterInfoPage()),
      GoRoute(path: '/practice', name: 'practice', builder: (_, _) => const PracticeDashboardPage()),
      GoRoute(path: '/practice/vocab', name: 'practice-vocab', builder: (_, _) => const VocabPracticePage()),
    ],
  );
});
