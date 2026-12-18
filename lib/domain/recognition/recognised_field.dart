// RQ-OCR-004 / RQ-OCR-005 / DEC-OCR-006
// Item form fields that a recognition can pre-fill.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

/// Item form field a recognised value can be proposed for -- RQ-OCR-004.
enum RecognisedField {
  name,
  category,
  brand,
  model,
  serialNumber,
  purchasePlace,
  purchasePrice,
  purchaseDate,
  warrantyEndDate;

  /// Whether the candidate value of this field is a date -- RQ-OCR-004.
  bool get isDate => this == purchaseDate || this == warrantyEndDate;
}
