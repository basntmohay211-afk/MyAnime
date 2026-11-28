import 'package:go_router/go_router.dart';

import 'pages/favourites_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'services/auth_service.dart';

// Home and Favourites are normal GoRoute pages (no ShellRoute).
final router = GoRouter(
  initialLocation: '/home',
  // Runs before every navigation: protects the pages and remembers the user.
  redirect: (context, state) {
    final loggedIn = AuthService.currentUser != null;
    final goingToLogin = state.matchedLocation == '/login';

    if (!loggedIn && !goingToLogin) return '/login';
    if (loggedIn && goingToLogin) return '/home';
    return null; // No redirect.
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/fav', builder: (context, state) => const FavouritesPage()),
  ],
);
