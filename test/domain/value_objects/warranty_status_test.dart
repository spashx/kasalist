// RQ-OBJ-020 / DEC-SCR-009
// Unit tests for warrantyStatusOf boundaries.
// Generated with Claude Code

import 'package:flutins/domain/value_objects/warranty_status.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _now = DateTime(2026, 6, 15, 14, 30);

// RQ-OBJ-020
void main() {
  group('warrantyStatusOf -- RQ-OBJ-020', () {
    test('Given no end date, When computing, Then status is none', () {
      expect(warrantyStatusOf(null, _now), WarrantyStatus.none);
    });

    test('Given an end date yesterday, When computing, Then expired', () {
      expect(
        warrantyStatusOf(DateTime(2026, 6, 14, 23, 59), _now),
        WarrantyStatus.expired,
      );
    });

    test('Given an end date today at midnight, When computing, Then '
        'expiring soon (calendar comparison)', () {
      expect(
        warrantyStatusOf(DateTime(2026, 6, 15), _now),
        WarrantyStatus.expiringSoon,
      );
    });

    test('Given an end date in exactly 30 days, When computing, Then '
        'expiring soon', () {
      expect(
        warrantyStatusOf(DateTime(2026, 7, 15), _now),
        WarrantyStatus.expiringSoon,
      );
    });

    test('Given an end date in 31 days, When computing, Then valid', () {
      expect(
        warrantyStatusOf(DateTime(2026, 7, 16), _now),
        WarrantyStatus.valid,
      );
    });
  });
}
