import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/widgets/main_shell.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/bloc/profile_cubit.dart';
import 'features/auth/presentation/screens/change_password_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/profile_screen.dart';
import 'features/auth/presentation/screens/sign_up_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/screens/update_profile_screen.dart';
import 'features/catalog/data/models/movie.dart';
import 'features/catalog/presentation/screens/catalog_screen.dart';
import 'features/catalog/presentation/screens/for_you_screen.dart';
import 'features/catalog/presentation/screens/movie_detail_screen.dart';
import 'features/catalog/presentation/screens/my_list_screen.dart';
import 'features/catalog/presentation/screens/paywall_screen.dart';
import 'features/catalog/presentation/screens/player_screen.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  final AuthBloc _authBloc;

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(_authBloc.stream),
    redirect: _redirect,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => const CatalogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/for-you',
                builder: (context, state) => const ForYouScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-list',
                builder: (context, state) => const MyListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => BlocProvider<ProfileCubit>(
                  create: (_) => getIt<ProfileCubit>(),
                  child: const ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => BlocProvider<ProfileCubit>(
          create: (_) => getIt<ProfileCubit>(),
          child: const UpdateProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/profile/change-password',
        builder: (context, state) => BlocProvider<ProfileCubit>(
          create: (_) => getIt<ProfileCubit>(),
          child: const ChangePasswordScreen(),
        ),
      ),
      GoRoute(
        path: '/movie/:id',
        builder: (context, state) =>
            MovieDetailScreen(movieId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/movie/:id/play',
        builder: (context, state) =>
            PlayerScreen(args: state.extra! as PlayerArgs),
      ),
      GoRoute(
        path: '/movie/:id/paywall',
        builder: (context, state) =>
            PaywallScreen(movie: state.extra! as Movie),
      ),
    ],
  );

  AppRouter(this._authBloc);

  String? _redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    final authPaths = ['/login', '/sign-up'];
    final isAuthRoute = authPaths.contains(location);

    return switch (_authBloc.state) {
      AuthInitial() ||
      AuthLoading() => location == '/splash' ? null : '/splash',
      AuthAuthenticated() =>
        (isAuthRoute || location == '/splash') ? '/explore' : null,
      AuthUnauthenticated() => isAuthRoute ? null : '/login',
      AuthError() => isAuthRoute ? null : '/login',
    };
  }
}
