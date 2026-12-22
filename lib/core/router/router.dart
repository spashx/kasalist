// RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001 / DEC-NFR-008 / DEC-OBJ-008 / DEC-SCR-004
// Declarative navigation graph for the application.
// All routes reference AppRoutes constants -- no inline path strings.
// RQ-INV-001 / DEC-INV-002: room inventory route.
// RQ-DET-008 / DEC-DET-010: edit route section query parameter.
// RQ-MED-013 / DEC-MED-015: shared file intake host above home; shared files
// passed to the item form as route extra.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/value_objects/external_file_batch.dart';
import '../../presentation/backup/backup_screen.dart';
import '../../presentation/external_files/shared_file_intake_host.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/item_detail/item_detail_screen.dart';
import '../../presentation/item_detail/photo_viewer_screen.dart';
import '../../presentation/item_form/item_form_screen.dart';
import '../../presentation/item_form/item_form_section.dart';
import '../../presentation/settings/settings_screen.dart';
import '../../presentation/tag_management/tag_management_screen.dart';
import 'app_routes.dart';

/// Shared files carried by a route extra, or null -- RQ-MED-013 / DEC-MED-015.
ExternalFileBatch? _externalFilesOf(GoRouterState state) {
  final extra = state.extra;
  return extra is ExternalFileBatch ? extra : null;
}

/// Application router singleton.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      // RQ-MED-013 / DEC-MED-015: home is the root of every stack.
      builder: (BuildContext context, GoRouterState state) =>
          const SharedFileIntakeHost(child: HomeScreen()),
    ),
    // itemCreate MUST precede itemEdit to prevent 'new' being captured as :id.
    GoRoute(
      path: AppRoutes.itemCreate,
      name: 'itemCreate',
      builder: (BuildContext context, GoRouterState state) =>
          ItemFormScreen(externalFiles: _externalFilesOf(state)),
    ),
    // RQ-INV-001 / DEC-INV-002: creation form in room inventory mode; a
    // missing or blank room opens the normal creation form.
    GoRoute(
      path: AppRoutes.roomInventory,
      name: 'roomInventory',
      builder: (BuildContext context, GoRouterState state) {
        final room = state.uri.queryParameters[AppRoutes.roomParam]?.trim();
        return ItemFormScreen(
          inventoryRoom: room == null || room.isEmpty ? null : room,
        );
      },
    ),
    // v2.0 (DEC-SCR-004): read-only detail view (RQ-DET-001).
    GoRoute(
      path: AppRoutes.itemDetail,
      name: 'itemDetail',
      builder: (BuildContext context, GoRouterState state) {
        final itemId = state.pathParameters[AppRoutes.idParam]!;
        return ItemDetailScreen(itemId: itemId);
      },
    ),
    // Full-screen photo viewer (RQ-DET-002).
    GoRoute(
      path: AppRoutes.itemPhotos,
      name: 'itemPhotos',
      builder: (BuildContext context, GoRouterState state) {
        final itemId = state.pathParameters[AppRoutes.idParam]!;
        final index =
            int.tryParse(state.pathParameters[AppRoutes.indexParam] ?? '') ?? 0;
        return PhotoViewerScreen(itemId: itemId, initialIndex: index);
      },
    ),
    GoRoute(
      path: AppRoutes.itemEdit,
      name: 'itemEdit',
      builder: (BuildContext context, GoRouterState state) {
        final itemId = state.pathParameters[AppRoutes.idParam]!;
        // RQ-DET-008 / DEC-DET-010: optional section to bring into view.
        return ItemFormScreen(
          itemId: itemId,
          externalFiles: _externalFilesOf(state),
          initialSection: ItemFormSection.fromName(
            state.uri.queryParameters[AppRoutes.sectionParam],
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.tagManagement,
      name: 'tagManagement',
      builder: (BuildContext context, GoRouterState state) =>
          const TagManagementScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      name: 'settings',
      builder: (BuildContext context, GoRouterState state) =>
          const SettingsScreen(),
    ),
    // RQ-BCK-001 / DEC-SCR-004
    GoRoute(
      path: AppRoutes.backup,
      name: 'backup',
      builder: (BuildContext context, GoRouterState state) =>
          const BackupScreen(),
    ),
  ],
);
