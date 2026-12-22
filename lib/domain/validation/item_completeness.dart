// RQ-OBJ-021 / RQ-OBJ-023 / DEC-OBJ-010 / DEC-OBJ-015
// Completeness rule of an item: a saved item lacking its category, its main
// photo, a proof document or a declared value is "incomplete". Pure Dart,
// derived from existing item fields; reused by the incomplete filter
// (RQ-SCR-013) and the room inventory (RQ-INV-003).
// Generated with Claude Code

import '../dossier/dossier.dart';
import '../entities/item.dart';

/// Completeness criterion an item may miss -- RQ-OBJ-023 / DEC-OBJ-015.
enum IncompleteField { category, mainPhoto, proofDocument, declaredValue }

/// Number of completeness criteria -- RQ-OBJ-023.
final int completenessCriteriaCount = IncompleteField.values.length;

/// Missing criteria of [item]; empty when the item is complete
/// (RQ-OBJ-023 / DEC-OBJ-015). The proof criteria come from RQ-DOS-001.
Set<IncompleteField> incompleteFieldsOf(Item item) {
  final missingProof = missingProofOf(item);
  return {
    if (item.category.trim().isEmpty) IncompleteField.category,
    if (item.mainPhoto == null) IncompleteField.mainPhoto,
    if (missingProof.contains(MissingProof.document))
      IncompleteField.proofDocument,
    if (missingProof.contains(MissingProof.value))
      IncompleteField.declaredValue,
  };
}

/// True when [item] misses at least one completeness criterion
/// (RQ-OBJ-021 / RQ-OBJ-023 / DEC-OBJ-015).
bool isIncomplete(Item item) => incompleteFieldsOf(item).isNotEmpty;

/// Number of completeness criteria [item] meets -- RQ-OBJ-023 / DEC-OBJ-015.
int metCriteriaOf(Item item) =>
    completenessCriteriaCount - incompleteFieldsOf(item).length;
