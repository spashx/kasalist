// RQ-SCR-013 / DEC-SCR-013 / RQ-DOS-001 / RQ-OBJ-019 / RQ-OBJ-020 / RQ-OBJ-021
// Dossier status values of the main screen filter and their predicate, built
// on the existing dossier, warranty and completeness rules. Pure Dart.
// Generated with Claude Code

import '../entities/item.dart';
import '../validation/item_completeness.dart';
import '../value_objects/warranty_status.dart';
import 'dossier.dart';

/// Dossier status a list filter can restrict to -- RQ-SCR-013 / DEC-SCR-013.
///
/// Persisted by [name] in saved searches (DEC-SCR-014); never rename a value.
enum DossierStatusFilter {
  /// Item lacking a proof document or a declared value (RQ-DOS-001).
  notJustified,

  /// Item showing the warranty indicator (RQ-OBJ-020).
  warranty,

  /// Item with neither purchase price nor replacement value (RQ-OBJ-019).
  withoutValue,

  /// Item lacking its category or its main photo (RQ-OBJ-021).
  incomplete;

  /// Value named [value], or null when unknown -- RQ-SCR-014 / DEC-SCR-016.
  static DossierStatusFilter? fromName(String? value) {
    for (final status in values) {
      if (status.name == value) return status;
    }
    return null;
  }
}

/// Warranty states showing the indicator (RQ-OBJ-020).
const Set<WarrantyStatus> _indicatedWarranties = {
  WarrantyStatus.expired,
  WarrantyStatus.expiringSoon,
};

/// True when [item] has the dossier [status] at [now] -- RQ-SCR-013 /
/// DEC-SCR-013.
bool matchesDossierStatus(
  Item item,
  DossierStatusFilter status,
  DateTime now,
) => switch (status) {
  DossierStatusFilter.notJustified => !isJustified(item),
  DossierStatusFilter.warranty => _indicatedWarranties.contains(
    warrantyStatusOf(item.warrantyEndDate, now),
  ),
  DossierStatusFilter.withoutValue => missingProofOf(
    item,
  ).contains(MissingProof.value),
  DossierStatusFilter.incomplete => isIncomplete(item),
};
