// RQ-OBJ-006 / RQ-OBJ-014 / RQ-OBJ-019 / RQ-LNG-001 / DEC-LNG-003
// Maps language-neutral validation codes to localized messages.
// Generated with Claude Code

import '../../domain/validation/item_validation.dart';
import '../../l10n/generated/app_localizations.dart';

/// Localized text of an [ItemValidationError] -- DEC-LNG-003.
/// RQ-OBJ-006 / RQ-OBJ-014 / RQ-OBJ-019 / RQ-LNG-001
extension ItemValidationErrorL10n on ItemValidationError {
  // RQ-OBJ-006 / RQ-OBJ-014 / RQ-OBJ-019 / RQ-LNG-001
  String message(AppLocalizations l10n) => switch (this) {
    ItemValidationError.nameRequired => l10n.validationNameRequired,
    ItemValidationError.categoryRequired => l10n.validationCategoryRequired,
    ItemValidationError.mainPhotoRequired => l10n.validationMainPhotoRequired,
    ItemValidationError.invalidAmount => l10n.validationInvalidAmount,
    ItemValidationError.propertyKeyRequired =>
      l10n.validationPropertyKeyRequired,
    ItemValidationError.duplicatePropertyKey =>
      l10n.validationDuplicatePropertyKey,
  };
}
