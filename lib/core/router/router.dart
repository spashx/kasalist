// RQ-NFR-001 / RQ-OBJ-009 / D-08 / D-27
// Declarative navigation graph for the application.
// All routes reference AppRoutes constants -- no inline path strings.
// Model: Claude Opus 4.6

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/backup/backup_screen.dart';
import '../../presentation/export/export_screen.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/item_form/item_form_screen.dart';
import '../../presentation/tag_management/tag_management_screen.dart';
import 'app_routes.dart';

/// Application router singleton.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (BuildContext context, GoRouterState state) =>
          const HomeScreen(),
    ),
    // itemCreate MUST precede itemEdit to prevent 'new' being captured as :id.
    GoRoute(
      path: AppRoutes.itemCreate,
      name: 'itemCreate',
      builder: (BuildContext context, GoRouterState state) =>
          const ItemFormScreen(),
    ),
    // v2.0 (D-100): /item/:id becomes the detail view (WP-5); until then it
    // keeps opening the form so that existing navigation still works.
    GoRoute(
      path: AppRoutes.itemDetail,
      name: 'itemDetail',
      builder: (BuildContext context, GoRouterState state) {
        final itemId = state.pathParameters[AppRoutes.idParam]!;
        return ItemFormScreen(itemId: itemId);
      },
    ),
    GoRoute(
      path: AppRoutes.itemEdit,
      name: 'itemEdit',
      builder: (BuildContext context, GoRouterState state) {
        final itemId = state.pathParameters[AppRoutes.idParam]!;
        return ItemFormScreen(itemId: itemId);
      },
    ),
    GoRoute(
      path: AppRoutes.tagManagement,
      name: 'tagManagement',
      builder: (BuildContext context, GoRouterState state) =>
          const TagManagementScreen(),
    ),
    GoRoute(
      path: AppRoutes.export,
      name: 'export',
      builder: (BuildContext context, GoRouterState state) =>
          const ExportScreen(),
    ),
    // RQ-BCK-001 / D-100
    GoRoute(
      path: AppRoutes.backup,
      name: 'backup',
      builder: (BuildContext context, GoRouterState state) =>
          const BackupScreen(),
    ),
  ],
);
