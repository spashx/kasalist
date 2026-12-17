// RQ-OBJ-004 / RQ-OBJ-006 / RQ-OBJ-014 / RQ-OBJ-019 / DEC-LNG-003
// Domain validation for item mandatory fields.
// Pure Dart -- no dependency on Flutter, Drift, or any infrastructure package.
//
// RQ-OBJ-004 (EARS): While an item is being created or edited, the system
// shall prevent the deletion of mandatory properties from the property
// collection.

import '../entities/item.dart';

// ---------------------------------------------------------------------------
// Field identifier constants
// ---------------------------------------------------------------------------

/// String keys that identify the mandatory item properties -- RQ-OBJ-004.
///
/// These keys are used:
///  - by [ItemValidator] to report which fields are invalid,
///  - by the presentation layer to know which properties must not be deleted.
abstract final class ItemMandatoryFields {
  ItemMandatoryFields._();

  static const String name = 'name';
  static const String category = 'category';
  static const String acquisitionDate = 'acquisitionDate';
  static const String mainPhoto = 'mainPhoto';

  /// All mandatory field identifiers in declaration order.
  static const List<String> all = [name, category, acquisitionDate, mainPhoto];

  /// Returns true when [fieldKey] identifies a mandatory property.
  /// RQ-OBJ-004
  static bool isMandatory(String fieldKey) => all.contains(fieldKey);
}

// ---------------------------------------------------------------------------
// Validation error codes -- DEC-LNG-003
// ---------------------------------------------------------------------------

/// Language-neutral validation error codes -- DEC-LNG-003 / RQ-LNG-001.
///
/// The presentation layer maps each code to a localized message.
enum ItemValidationError {
  /// RQ-OBJ-006: name is blank.
  nameRequired,

  /// RQ-OBJ-006: category is blank.
  categoryRequired,

  /// RQ-OBJ-006: no main photo.
  mainPhotoRequired,

  /// RQ-OBJ-019: amount is not a non-negative number with <= 2 decimals.
  invalidAmount,

  /// RQ-OBJ-014: custom property key is empty.
  propertyKeyRequired,

  /// RQ-OBJ-014: custom property key duplicates another key of the item.
  duplicatePropertyKey,
}

// ---------------------------------------------------------------------------
// Validator
// ---------------------------------------------------------------------------

/// Validates the mandatory-field constraints for an [Item] -- RQ-OBJ-004.
///
/// Usage:
/// ```dart
/// final errors = ItemValidator.validate(item);
/// if (errors.isEmpty) { /* valid */ }
/// ```
abstract final class ItemValidator {
  ItemValidator._();

  /// Returns a map of field identifier to error code for every violated
  /// mandatory constraint.
  ///
  /// Returns an empty map when [item] satisfies all constraints.
  /// Field identifier keys match the constants defined in [ItemMandatoryFields].
  /// RQ-OBJ-004
  static Map<String, ItemValidationError> validate(Item item) {
    final errors = <String, ItemValidationError>{};

    if (item.name.trim().isEmpty) {
      errors[ItemMandatoryFields.name] = ItemValidationError.nameRequired;
    }

    if (item.category.trim().isEmpty) {
      errors[ItemMandatoryFields.category] =
          ItemValidationError.categoryRequired;
    }

    // acquisitionDate is a non-nullable DateTime -- always present by construction.

    if (item.mainPhoto == null) {
      errors[ItemMandatoryFields.mainPhoto] =
          ItemValidationError.mainPhotoRequired;
    }

    return errors;
  }

  /// Convenience helper; returns true when [item] has no validation errors.
  /// RQ-OBJ-004
  static bool isValid(Item item) => validate(item).isEmpty;

  /// Validates a custom property key -- RQ-OBJ-014.
  ///
  /// [otherKeys] are the keys of the *other* properties of the same item.
  /// Returns `null` when [key] is acceptable.
  static ItemValidationError? validatePropertyKey(
    String key,
    Iterable<String> otherKeys,
  ) {
    final normalized = key.trim().toLowerCase();
    if (normalized.isEmpty) return ItemValidationError.propertyKeyRequired;
    final clash = otherKeys.any((k) => k.trim().toLowerCase() == normalized);
    return clash ? ItemValidationError.duplicatePropertyKey : null;
  }
}
