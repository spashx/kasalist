// RQ-LNG-002 / RQ-SET-004 / DEC-LNG-004 / DEC-NFR-017
// Direct test of the locale formats of dates and monetary amounts
// (MIGRATION-REQUIREMENTS-REVIEW.md: RQ-LNG-002 had no direct test).
// Generated with Claude Code

import 'package:flutins/core/formatting/app_formatters.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

const String _fr = 'fr';
const String _en = 'en';
const String _eur = 'EUR';
const Money _amount = Money(123450);

// French uses a narrow no-break space (U+202F) between thousands and a
// no-break space (U+00A0) before the symbol (CLDR).
const String _frDate = '12 déc. 2026';
const String _frDateTime = '12 déc. 2026 14:05';
const String _frMoney = '1\u202f234,50\u00a0€';
const String _frInput = '1234,50';
const String _enDate = 'Dec 12, 2026';
const String _enDateTime = 'Dec 12, 2026 14:05';
const String _enMoney = '€1,234.50';
const String _enInput = '1234.50';
const String _usd = 'USD';
const String _enMoneyUsd = '\$1,234.50';

// RQ-LNG-002
void main() {
  final when = DateTime(2026, 12, 12, 14, 5);

  setUpAll(() async {
    await initializeDateFormatting(_fr);
    await initializeDateFormatting(_en);
  });

  group('AppFormatters -- RQ-LNG-002', () {
    test('Given the French language, When a date, a date-time and an amount '
        'are formatted, Then French conventions apply', () {
      const f = AppFormatters(_fr, _eur);
      expect(f.date(when), _frDate);
      expect(f.dateTime(when), _frDateTime);
      expect(f.money(_amount), _frMoney);
      expect(f.moneyInput(_amount), _frInput);
    });

    test('Given the English language, When a date, a date-time and an amount '
        'are formatted, Then English conventions apply', () {
      const f = AppFormatters(_en, _eur);
      expect(f.date(when), _enDate);
      expect(f.dateTime(when), _enDateTime);
      expect(f.money(_amount), _enMoney);
      expect(f.moneyInput(_amount), _enInput);
    });
  });

  // RQ-SET-004: a currency change relabels the amount, never converts it.
  test('Given an amount, When the inventory currency changes from EUR to USD, '
      'Then the same number is shown with the new symbol -- RQ-SET-004', () {
    expect(const AppFormatters(_en, _eur).money(_amount), _enMoney);
    expect(const AppFormatters(_en, _usd).money(_amount), _enMoneyUsd);
  });
}
