// RQ-OCR-004 / RQ-OCR-005 / RQ-OCR-010 / RQ-OCR-012 / DEC-OCR-009 / RQ-LNG-001
// Translated names of the recognised fields, recognition languages and predefined categories.
// Generated with Claude Code

import '../../../domain/recognition/category_option.dart';
import '../../../domain/recognition/english_recognition_rules.dart';
import '../../../domain/recognition/french_recognition_rules.dart';
import '../../../domain/recognition/predefined_category.dart';
import '../../../domain/recognition/recognised_field.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Form label of [field] -- RQ-OCR-005 / RQ-LNG-001.
String recognisedFieldLabel(AppLocalizations l10n, RecognisedField field) =>
    switch (field) {
      RecognisedField.name => l10n.fieldName,
      RecognisedField.category => l10n.fieldCategory,
      RecognisedField.brand => l10n.fieldBrand,
      RecognisedField.model => l10n.fieldModel,
      RecognisedField.serialNumber => l10n.fieldSerialNumber,
      RecognisedField.purchasePlace => l10n.fieldPurchasePlace,
      RecognisedField.purchasePrice => l10n.fieldPurchasePrice,
      RecognisedField.purchaseDate => l10n.fieldAcquisitionDate,
      RecognisedField.warrantyEndDate => l10n.fieldWarrantyEnd,
    };

/// Translated name of a recognition language; a language without a
/// translation shows its code -- RQ-OCR-010 / RQ-OCR-012.
String recognitionLanguageName(AppLocalizations l10n, String code) =>
    switch (code) {
      EnglishRecognitionRules.code => l10n.recognitionLanguageEnglish,
      FrenchRecognitionRules.code => l10n.recognitionLanguageFrench,
      _ => code.toUpperCase(),
    };

/// Translated name of a predefined category -- RQ-OCR-004 / DEC-OCR-009.
String predefinedCategoryLabel(
  AppLocalizations l10n,
  PredefinedCategory category,
) => switch (category) {
  PredefinedCategory.electronics => l10n.categoryElectronics,
  PredefinedCategory.appliances => l10n.categoryAppliances,
  PredefinedCategory.furniture => l10n.categoryFurniture,
  PredefinedCategory.jewellery => l10n.categoryJewellery,
  PredefinedCategory.art => l10n.categoryArt,
  PredefinedCategory.clothing => l10n.categoryClothing,
  PredefinedCategory.sports => l10n.categorySports,
  PredefinedCategory.tools => l10n.categoryTools,
  PredefinedCategory.vehicles => l10n.categoryVehicles,
  PredefinedCategory.music => l10n.categoryMusic,
  PredefinedCategory.kitchen => l10n.categoryKitchen,
  PredefinedCategory.other => l10n.categoryOther,
};

/// Categories the item form proposes, as extractor options: the predefined
/// ones, then the [existing] inventory categories -- RQ-OCR-004.
List<CategoryOption> recognitionCategoryOptions(
  AppLocalizations l10n,
  Iterable<String> existing,
) {
  final predefined = [
    for (final c in PredefinedCategory.values)
      CategoryOption(predefinedCategoryLabel(l10n, c), predefined: c),
  ];
  final labels = {for (final o in predefined) o.label};
  return [
    ...predefined,
    for (final e in existing)
      if (!labels.contains(e)) CategoryOption(e),
  ];
}
