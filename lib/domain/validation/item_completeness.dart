// RQ-OBJ-021 / DEC-OBJ-010
// Completeness rule of an item: a saved item lacking its category or its main
// photo is "incomplete". Pure Dart, derived from existing item fields; reused
// by the incomplete filter (RQ-SCR-013) and the room inventory (RQ-INV-003).
// Generated with Claude Code

import '../entities/item.dart';

/// Property whose absence makes an item incomplete -- RQ-OBJ-021.
enum IncompleteField { category, mainPhoto }

/// Missing properties of [item]; empty when the item is complete
/// (RQ-OBJ-021 / DEC-OBJ-010).
Set<IncompleteField> incompleteFieldsOf(Item item) => {
  if (item.category.trim().isEmpty) IncompleteField.category,
  if (item.mainPhoto == null) IncompleteField.mainPhoto,
};

/// True when [item] lacks its category or its main photo
/// (RQ-OBJ-021 / DEC-OBJ-010).
bool isIncomplete(Item item) => incompleteFieldsOf(item).isNotEmpty;
