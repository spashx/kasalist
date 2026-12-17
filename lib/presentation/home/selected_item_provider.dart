// RQ-NFR-003 / DEC-SCR-005
// Id of the item shown in the detail pane of the master-detail layout.
// Generated with Claude Code

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selected_item_provider.g.dart';

/// Item currently displayed in the detail pane (wide layout) -- DEC-SCR-005.
/// RQ-NFR-003
@riverpod
class SelectedItemId extends _$SelectedItemId {
  // RQ-NFR-003
  @override
  String? build() => null;

  // RQ-NFR-003
  void select(String id) => state = id;

  // RQ-NFR-003
  void clear() => state = null;
}
