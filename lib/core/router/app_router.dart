import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aroma_tracker/features/dashboard/screens/dashboard_screen.dart';
import 'package:aroma_tracker/features/oils/screens/oils_list_screen.dart';
import 'package:aroma_tracker/features/oils/screens/oil_details_screen.dart';
import 'package:aroma_tracker/features/oils/screens/add_edit_oil_screen.dart';
import 'package:aroma_tracker/features/blends/screens/blends_list_screen.dart';
import 'package:aroma_tracker/core/router/scaffold_with_nav_bar.dart';

/// App routes
class AppRoutes {
  static const dashboard = '/';
  static const oils = '/oils';
  static const oilDetails = '/oils/:id';
  static const addOil = '/oils/add';
  static const editOil = '/oils/:id/edit';
  static const blends = '/blends';
  static const encyclopedia = '/encyclopedia';
  static const profile = '/profile';
}

/// Root navigation key for the app
final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Shell navigation key for nested navigation
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Go Router configuration
final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.dashboard,
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return ScaffoldWithNavBar(child: child);
      },
      routes: [
        // Dashboard
        GoRoute(
          path: AppRoutes.dashboard,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DashboardScreen(),
          ),
        ),

        // Oils List
        GoRoute(
          path: AppRoutes.oils,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: OilsListScreen(),
          ),
        ),

        // Blends List
        GoRoute(
          path: AppRoutes.blends,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: BlendsListScreen(),
          ),
        ),

        // Encyclopedia (placeholder)
        GoRoute(
          path: AppRoutes.encyclopedia,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: Placeholder(),
          ),
        ),

        // Profile (placeholder)
        GoRoute(
          path: AppRoutes.profile,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: Placeholder(),
          ),
        ),
      ],
    ),

    // Full screen routes (outside shell)
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.addOil,
      builder: (context, state) => const AddEditOilScreen(),
    ),

    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.editOil,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return AddEditOilScreen(oilId: id);
      },
    ),

    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: AppRoutes.oilDetails,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return OilDetailsScreen(oilId: id);
      },
    ),
  ],
);
