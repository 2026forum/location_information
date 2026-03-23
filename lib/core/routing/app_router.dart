import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_service.dart';
import '../../features/auth/screens/sign_in_screen.dart';
import '../../features/posts/screens/create_post_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/posts/screens/feed_screen.dart';
import '../../features/posts/screens/post_detail_screen.dart';
import '../constants/route_paths.dart';
import 'auth_refresh_notifier.dart';

/// Application router. Handles auth redirect and all routes.
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final AuthRefreshNotifier _authRefresh = AuthRefreshNotifier();

  static GoRouter createRouter() {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      refreshListenable: _authRefresh,
      initialLocation: RoutePaths.feed,
      redirect: (context, state) {
        final signedIn = AuthService.instance.currentUser != null;
        final isSignInRoute = state.matchedLocation == RoutePaths.signIn;

        if (!signedIn && !isSignInRoute) {
          return RoutePaths.signIn;
        }
        if (signedIn && isSignInRoute) {
          return RoutePaths.feed;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: RoutePaths.feed,
          builder: (_, state) => const FeedScreen(),
        ),
        GoRoute(
          path: RoutePaths.signIn,
          builder: (_, state) => const SignInScreen(),
        ),
        GoRoute(
          path: RoutePaths.settings,
          builder: (_, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: RoutePaths.createPost,
          builder: (_, state) => const CreatePostScreen(),
        ),
        GoRoute(
          path: RoutePaths.postDetail,
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return PostDetailScreen(postId: id);
          },
        ),
      ],
    );
  }
}
