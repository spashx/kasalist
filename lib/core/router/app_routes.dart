// RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001 / DEC-NFR-008 / DEC-SCR-004
// All named route paths are declared here as constants.
// No route string may appear outside this file.
// v2.0: route map of ADR-SCR-002 DEC-SCR-004 and location builders.
// Generated with Claude Code (v2.0 changes)

abstract final class AppRoutes {
  AppRoutes._();

  static const String idParam = 'id';
  static const String indexParam = 'index';

  static const String home = '/';
  static const String itemCreate = '/item/new';

  /// Read-only detail view -- RQ-DET-001 / DEC-SCR-004.
  static const String itemDetail = '/item/:$idParam';

  /// Edit form -- RQ-OBJ-009 (amended) / DEC-SCR-004.
  static const String itemEdit = '/item/:$idParam/edit';

  /// Full-screen photo viewer -- RQ-DET-002 / DEC-SCR-004.
  static const String itemPhotos = '/item/:$idParam/photos/:$indexParam';

  static const String tagManagement = '/tags';

  /// Settings -- RQ-SET-001 / DEC-SCR-004.
  static const String settings = '/settings';

  /// Backup and restore -- RQ-BCK-001 / DEC-SCR-004.
  static const String backup = '/settings/backup';

  // -- Location builders ------------------------------------------------------

  // RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001
  static String itemDetailOf(String id) => '/item/$id';
  // RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001
  static String itemEditOf(String id) => '/item/$id/edit';
  // RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001
  static String itemPhotosOf(String id, int index) => '/item/$id/photos/$index';
}
