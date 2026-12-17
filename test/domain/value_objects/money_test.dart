// RQ-OBJ-019 / RQ-SCR-006 / DEC-NFR-016
// Unit tests for the Money value object (parsing, formatting, arithmetic).
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/value_objects/money.dart';

const int _twelveUnits = 1200;
const int _twelveFifty = 1250;
const int _thousandsAmount = 123456;

// RQ-OBJ-019 / RQ-SCR-006
void main() {
  group('Money.tryParse -- RQ-OBJ-019', () {
    const valid = <String, int>{
      '12': _twelveUnits,
      '12.5': _twelveFifty,
      '12,50': _twelveFifty,
      '1 234,56': _thousandsAmount,
      '0': 0,
    };
    valid.forEach((input, expected) {
      test(
        "Given '$input', When parsed, Then minor units are $expected",
        () => expect(Money.tryParse(input)?.minorUnits, expected),
      );
    });

    const invalid = ['', '-1', '1.234', 'abc', '1,2,3'];
    for (final input in invalid) {
      test(
        "Given '$input', When parsed, Then the result is null",
        () => expect(Money.tryParse(input), isNull),
      );
    }
  });

  group('Money.toDecimalString -- RQ-OBJ-019', () {
    test('Given 1250 minor units, When formatted, Then it is 12.50', () {
      expect(const Money(_twelveFifty).toDecimalString(), '12.50');
    });

    test('Given 5 minor units, When formatted, Then cents are padded', () {
      expect(const Money(5).toDecimalString(), '0.05');
    });

    test('Given zero, When formatted, Then it is 0.00', () {
      expect(Money.zero.toDecimalString(), '0.00');
    });

    test('Given 1250 minor units, When read as major units, Then 12.5', () {
      expect(const Money(_twelveFifty).asMajorUnits, 12.5);
    });
  });

  group('Money operators -- RQ-SCR-006', () {
    test('Given two amounts, When added, Then minor units are summed', () {
      expect(
        const Money(_twelveUnits) + const Money(_twelveFifty),
        const Money(_twelveUnits + _twelveFifty),
      );
    });

    test('Given two amounts, When compared, Then order follows amount', () {
      expect(const Money(1).compareTo(const Money(2)), isNegative);
      expect(const Money(2).compareTo(const Money(1)), isPositive);
      expect(const Money(2).compareTo(const Money(2)), isZero);
    });

    test('Given equal amounts, When compared with ==, Then equal hashes', () {
      expect(const Money(_twelveUnits), const Money(_twelveUnits));
      expect(
        const Money(_twelveUnits).hashCode,
        const Money(_twelveUnits).hashCode,
      );
      expect(const Money(_twelveUnits), isNot(const Money(_twelveFifty)));
    });

    test('Given an amount, When printed, Then it shows the decimal', () {
      expect(const Money(_twelveFifty).toString(), 'Money(12.50)');
    });
  });

  group('Money.tryParse limits -- RQ-OBJ-019 (D6)', () {
    test('Given a 20-digit amount, When parsed, Then null (D6)', () {
      expect(Money.tryParse('99999999999999999999'), isNull);
    });

    test('Given 13 integer digits, When parsed, Then null (D6)', () {
      expect(Money.tryParse('1' * (Money.maxIntegerDigits + 1)), isNull);
    });

    test('Given 12 integer digits, When parsed, Then a valid amount (D6)', () {
      final money = Money.tryParse('9' * Money.maxIntegerDigits);
      expect(money, isNotNull);
      expect(money!.minorUnits, 99999999999900);
    });
  });
}
