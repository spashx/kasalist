// RQ-OBJ-020 / DEC-SCR-009
// Warranty status of an item derived from its end date.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

/// Warranty state shown as a badge -- RQ-OBJ-020.
enum WarrantyStatus { none, valid, expiringSoon, expired }

/// Number of days before the end date during which a warranty is "expiring
/// soon" -- RQ-OBJ-020.
const int warrantyExpiringSoonDays = 30;

/// Computes the [WarrantyStatus] of a warranty ending on [endDate] -- RQ-OBJ-020.
///
/// Calendar dates are compared (time of day ignored). A warranty ending today
/// is still valid; it is expiring soon when it ends within the next
/// [warrantyExpiringSoonDays] days (inclusive) and expired when it ended
/// before today.
WarrantyStatus warrantyStatusOf(DateTime? endDate, DateTime now) {
  if (endDate == null) return WarrantyStatus.none;
  final today = DateTime(now.year, now.month, now.day);
  final end = DateTime(endDate.year, endDate.month, endDate.day);
  if (end.isBefore(today)) return WarrantyStatus.expired;
  final limit = DateTime(
    today.year,
    today.month,
    today.day + warrantyExpiringSoonDays,
  );
  if (!end.isAfter(limit)) return WarrantyStatus.expiringSoon;
  return WarrantyStatus.valid;
}
