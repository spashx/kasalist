// RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001 / DEC-NFR-008 / DEC-SCR-004
// All named route paths are declared here as constants.
// No route string may appear outside this file.
// v2.0: route map of ADR-SCR-002 DEC-SCR-004 and location builders.
// RQ-INV-001 / DEC-INV-002: room inventory route with its room query parameter.
// RQ-DET-008 / RQ-OBJ-024 / DEC-DET-010: edit route with its section query parameter.
// Generated with Claude Code (v2.0 changes)

abstract final class AppRoutes {
  AppRoutes._();

  static const String idParam = 'id';
  static const String indexParam = 'index';

  /// Query parameter carrying the inventoried room -- RQ-INV-001 / DEC-INV-002.
  static const String roomParam = 'room';

  /// Query parameter naming the edit form section to show -- RQ-DET-008 /
  /// DEC-DET-010.
  static const String sectionParam = 'section';

  static const String home = '/';
  static const String itemCreate = '/item/new';

  /// Read-only detail view -- RQ-DET-001 / DEC-SCR-004.
  static const String itemDetail = '/item/:$idParam';

  /// Edit form -- RQ-OBJ-009 (amended) / DEC-SCR-004.
  static const String itemEdit = '/item/:$idParam/edit';

  /// Full-screen photo viewer -- RQ-DET-002 / DEC-SCR-004.
  static const String itemPhotos = '/item/:$idParam/photos/:$indexParam';

  /// Item creation form in room inventory mode -- RQ-INV-001 / DEC-INV-002.
  static const String roomInventory = '/inventory';

  static const String tagManagement = '/tags';

  /// Settings -- RQ-SET-001 / DEC-SCR-004.
  static const String settings = '/settings';

  /// Backup and restore -- RQ-BCK-001 / DEC-SCR-004.
  static const String backup = '/settings/backup';

  // -- Location builders ------------------------------------------------------

  // RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001
  static String itemDetailOf(String id) => '/item/$id';

  /// Edit location of item [id], showing [section] when given -- RQ-OBJ-009 /
  /// RQ-DET-008 / DEC-DET-010.
  static String itemEditOf(String id, {String? section}) => Uri(
    path: '/item/$id/edit',
    queryParameters: section == null ? null : {sectionParam: section},
  ).toString();
  // RQ-NFR-001 / RQ-OBJ-009 / RQ-DET-001 / RQ-DET-002 / RQ-SET-001 / RQ-BCK-001
  static String itemPhotosOf(String id, int index) => '/item/$id/photos/$index';

  /// Room inventory location of [room], URI-encoded -- RQ-INV-001 / DEC-INV-002.
  static String roomInventoryOf(String room) =>
      Uri(path: roomInventory, queryParameters: {roomParam: room}).toString();
}
