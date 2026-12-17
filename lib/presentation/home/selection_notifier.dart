// RQ-SEL-001 / RQ-SEL-002 / RQ-SEL-003 / RQ-SEL-004 / DEC-SEL-001 / DEC-SCR-007
// Riverpod synchronous Notifier managing multi-selection state on the home
// screen. Owns the set of selected item ids and the active/inactive flag.
// v2.0: selectAll adds to the selection (DEC-SCR-007).
// Generated with Claude Code (v2.0 changes)

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'selection_notifier.g.dart';

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

/// Immutable selection state held by [SelectionNotifier] -- DEC-SEL-001.
/// RQ-SEL-001 / RQ-SEL-002 / RQ-SEL-003 / RQ-SEL-004
class SelectionState {
  const SelectionState({this.selectedIds = const {}, this.isActive = false});

  /// Ids of currently selected items.
  final Set<String> selectedIds;

  /// Whether multi-selection mode is active.
  final bool isActive;

  /// Number of selected items (convenience getter).
  /// RQ-SEL-001 / RQ-SEL-002 / RQ-SEL-003 / RQ-SEL-004
  int get count => selectedIds.length;

  // RQ-SEL-001 / RQ-SEL-002 / RQ-SEL-003 / RQ-SEL-004
  SelectionState copyWith({Set<String>? selectedIds, bool? isActive}) {
    return SelectionState(
      selectedIds: selectedIds ?? this.selectedIds,
      isActive: isActive ?? this.isActive,
    );
  }
}

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

/// Manages multi-selection mode for the home screen item list -- DEC-SEL-001.
///
/// - [enterSelectionMode]: activates selection and marks the first item (RQ-SEL-001).
/// - [toggleItem]: adds or removes an item; exits if selection becomes empty.
/// - [selectAll]: ADDS the given ids to the current selection (RQ-SEL-003 / DEC-SCR-007).
/// - [cancel]: clears all selections and exits selection mode (RQ-SEL-002).
@riverpod
class SelectionNotifier extends _$SelectionNotifier {
  // RQ-SEL-002 / RQ-SEL-003 / RQ-SEL-001
  @override
  SelectionState build() => const SelectionState();

  /// Enters multi-selection mode and selects [itemId] -- RQ-SEL-001 / DEC-SEL-001.
  void enterSelectionMode(String itemId) {
    state = SelectionState(selectedIds: {itemId}, isActive: true);
  }

  /// Toggles the selection of [itemId] -- DEC-SEL-001.
  ///
  /// If the resulting set is empty, selection mode is exited automatically.
  /// RQ-SEL-002 / RQ-SEL-003 / RQ-SEL-001
  void toggleItem(String itemId) {
    final current = Set<String>.from(state.selectedIds);
    if (current.contains(itemId)) {
      current.remove(itemId);
    } else {
      current.add(itemId);
    }

    if (current.isEmpty) {
      state = const SelectionState();
    } else {
      state = state.copyWith(selectedIds: current);
    }
  }

  /// Adds [ids] to the current selection -- RQ-SEL-003 / RQ-SEL-004 / DEC-SCR-007.
  ///
  /// Callers pass the DISPLAYED items only. If [ids] is empty the call is
  /// ignored. Activates selection mode when it was not active.
  void selectAll(Iterable<String> ids) {
    if (ids.isEmpty) return;
    state = SelectionState(
      selectedIds: {...state.selectedIds, ...ids},
      isActive: true,
    );
  }

  /// Clears all selections and exits selection mode -- RQ-SEL-002 / DEC-SEL-001.
  void cancel() {
    state = const SelectionState();
  }
}
