import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../screens/create_recipe_screen.dart';
import '../screens/discover_feed_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/recipe_details_screen.dart';
import '../screens/search_screen.dart';
import '../screens/sign_in_screen.dart';
import '../screens/splash_screen.dart';
import '../widgets/main_shell.dart';

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    // Run redirect again every time AuthProvider calls notifyListeners().
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      // Wait on the splash screen until we know if a session was saved.
      if (!auth.isInitialized) return location == '/splash' ? null : '/splash';
      final onSignIn = location == '/sign-in';
      if (!auth.isSignedIn) return onSignIn ? null : '/sign-in';
      if (onSignIn || location == '/splash') return '/feed';
      return null; // no redirect
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) =>
            RecipeDetailsScreen(recipeId: state.pathParameters['id']!),
      ),
      // Another user's profile. Above the shell, so it opens full screen
      // with a back arrow, like the recipe details.
      GoRoute(
        path: '/user/:id',
        builder: (context, state) =>
            ProfileScreen(userId: state.pathParameters['id']!),
      ),
      // The four tabs that share the bottom navigation bar.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/feed',
                builder: (context, state) => const DiscoverFeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/create',
                builder: (context, state) => const CreateRecipeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
