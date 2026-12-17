// RQ-OBJ-019 / RQ-SCR-006 / DEC-NFR-016 / DEC-NFR-018 / RQ-SET-004
// Monetary amount value object, stored as integer minor units (cents).
// Pure Dart -- no dependency on Flutter, Drift, or Riverpod.
// Generated with Claude Code

/// Non-negative monetary amount in the inventory currency -- RQ-OBJ-019 / DEC-NFR-016.
///
/// The currency itself is an inventory-wide setting (DEC-NFR-017), so [Money] only
/// carries the amount, expressed in minor units (1/100 of the currency unit).
class Money implements Comparable<Money> {
  const Money(this.minorUnits)
    : assert(minorUnits >= 0, 'Money cannot be negative (RQ-OBJ-019)');

  /// Number of minor units per major unit (cents per euro / dollar ...).
  static const int minorUnitsPerUnit = 100;

  /// Maximum number of decimals accepted by [tryParse] -- RQ-OBJ-019.
  static const int maxDecimals = 2;

  static const Money zero = Money(0);

  /// Maximum number of digits of the integer part accepted by [tryParse], so
  /// the amount in cents always fits in 64 bits -- RQ-OBJ-019.
  static const int maxIntegerDigits = 12;

  static final RegExp _pattern = RegExp(
    '^\\d{1,$maxIntegerDigits}([.,]\\d{1,$maxDecimals})?\$',
  );
  static final RegExp _groupingSeparators = RegExp(r"[\s  ']");

  /// Amount in minor units (cents).
  final int minorUnits;

  /// Parses a user-entered amount -- RQ-OBJ-019.
  ///
  /// Accepts digits with an optional `.` or `,` decimal separator and at most
  /// two decimals; spaces, non-breaking spaces and apostrophes used as
  /// thousands separators are ignored. Returns `null` for any other input
  /// (negative numbers, letters, three decimals, empty text).
  static Money? tryParse(String input) {
    final cleaned = input.trim().replaceAll(_groupingSeparators, '');
    if (!_pattern.hasMatch(cleaned)) return null;

    final parts = cleaned.split(RegExp('[.,]'));
    final units = int.tryParse(parts.first);
    final cents = parts.length > 1
        ? int.tryParse(parts[1].padRight(maxDecimals, '0'))
        : 0;
    if (units == null || cents == null) return null;
    return Money(units * minorUnitsPerUnit + cents);
  }

  /// Plain decimal representation with a `.` separator (e.g. `1234.50`),
  /// used to pre-fill input fields and in data exports.
  /// RQ-OBJ-019 / RQ-SCR-006
  String toDecimalString() {
    final units = minorUnits ~/ minorUnitsPerUnit;
    final cents = (minorUnits % minorUnitsPerUnit).toString().padLeft(
      maxDecimals,
      '0',
    );
    return '$units.$cents';
  }

  /// Amount as a double in major units, for display formatting only.
  /// RQ-OBJ-019 / RQ-SCR-006
  double get asMajorUnits => minorUnits / minorUnitsPerUnit;

  Money operator +(Money other) => Money(minorUnits + other.minorUnits);

  // RQ-OBJ-019 / RQ-SCR-006
  @override
  int compareTo(Money other) => minorUnits.compareTo(other.minorUnits);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money && minorUnits == other.minorUnits;

  // RQ-OBJ-019 / RQ-SCR-006
  @override
  int get hashCode => minorUnits.hashCode;

  // RQ-OBJ-019 / RQ-SCR-006
  @override
  String toString() => 'Money(${toDecimalString()})';
}
