// RQ-OBJ-001 / RQ-MED-010 / RQ-SCR-002 / RQ-OBJ-018 / RQ-LNG-001
// Localized labels of domain enums and the predefined category list.
// Generated with Claude Code

import '../../domain/entities/item_condition.dart';
import '../../domain/entities/media_attachment.dart';
import '../../domain/value_objects/sort_option.dart';
import '../../l10n/generated/app_localizations.dart';

// RQ-OBJ-001 / RQ-MED-010 / RQ-SCR-002 / RQ-OBJ-018 / RQ-LNG-001
extension ItemConditionLabel on ItemCondition {
  // RQ-OBJ-001 / RQ-MED-010 / RQ-SCR-002 / RQ-OBJ-018 / RQ-LNG-001
  String label(AppLocalizations l10n) => switch (this) {
    ItemCondition.newItem => l10n.conditionNew,
    ItemCondition.veryGood => l10n.conditionVeryGood,
    ItemCondition.good => l10n.conditionGood,
    ItemCondition.fair => l10n.conditionFair,
    ItemCondition.poor => l10n.conditionPoor,
  };
}

// RQ-OBJ-001 / RQ-MED-010 / RQ-SCR-002 / RQ-OBJ-018 / RQ-LNG-001
extension DocumentTypeLabel on DocumentType {
  // RQ-OBJ-001 / RQ-MED-010 / RQ-SCR-002 / RQ-OBJ-018 / RQ-LNG-001
  String label(AppLocalizations l10n) => switch (this) {
    DocumentType.invoice => l10n.documentTypeInvoice,
    DocumentType.warranty => l10n.documentTypeWarranty,
    DocumentType.manual => l10n.documentTypeManual,
    DocumentType.certificate => l10n.documentTypeCertificate,
    DocumentType.other => l10n.documentTypeOther,
  };
}

// RQ-OBJ-001 / RQ-MED-010 / RQ-SCR-002 / RQ-OBJ-018 / RQ-LNG-001
extension ItemSortFieldLabel on ItemSortField {
  // RQ-OBJ-001 / RQ-MED-010 / RQ-SCR-002 / RQ-OBJ-018 / RQ-LNG-001
  String label(AppLocalizations l10n) => switch (this) {
    ItemSortField.name => l10n.fieldName,
    ItemSortField.category => l10n.fieldCategory,
    ItemSortField.acquisitionDate => l10n.fieldAcquisitionDate,
    ItemSortField.purchasePrice => l10n.fieldPurchasePrice,
    ItemSortField.replacementValue => l10n.fieldReplacementValue,
    ItemSortField.room => l10n.fieldRoom,
    ItemSortField.createdAt => l10n.fieldCreatedAt,
  };
}

/// Predefined category suggestions in the active language -- RQ-OBJ-018.
List<String> predefinedCategories(AppLocalizations l10n) => [
  l10n.categoryElectronics,
  l10n.categoryAppliances,
  l10n.categoryFurniture,
  l10n.categoryJewellery,
  l10n.categoryArt,
  l10n.categoryClothing,
  l10n.categorySports,
  l10n.categoryTools,
  l10n.categoryVehicles,
  l10n.categoryMusic,
  l10n.categoryKitchen,
  l10n.categoryOther,
];
