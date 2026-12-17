// RQ-LNG-002 / RQ-OBJ-019 / RQ-SCR-006 / DEC-LNG-004
// Locale-aware formatting of dates and monetary amounts, shared by the UI
// and the PDF report.
// Generated with Claude Code

import 'package:intl/intl.dart';

import '../../domain/value_objects/money.dart';

/// Formats values for display according to a locale -- RQ-LNG-002 / DEC-LNG-004.
class AppFormatters {
  const AppFormatters(this.localeName, this.currencyCode);

  /// Locale identifier such as `fr` or `en` (from AppLocalizations.localeName).
  final String localeName;

  /// ISO 4217 code of the inventory currency (DEC-NFR-017).
  final String currencyCode;

  static const int _currencyDecimals = 2;

  /// Medium date, e.g. "12 déc. 2026" / "Dec 12, 2026".
  /// RQ-LNG-002
  String date(DateTime value) =>
      DateFormat.yMMMd(localeName).format(value.toLocal());

  /// Date and time, used for "last backup" and report generation stamps.
  /// RQ-LNG-002
  String dateTime(DateTime value) =>
      DateFormat.yMMMd(localeName).add_Hm().format(value.toLocal());

  /// Amount with currency symbol, e.g. "1 234,50 €" / "€1,234.50".
  /// RQ-LNG-002
  String money(Money value) => NumberFormat.currency(
    locale: localeName,
    name: currencyCode,
    symbol: NumberFormat.simpleCurrency(
      locale: localeName,
      name: currencyCode,
    ).currencySymbol,
    decimalDigits: _currencyDecimals,
  ).format(value.asMajorUnits);

  /// Amount without symbol for input fields, e.g. "1234,50" / "1234.50".
  /// RQ-LNG-002
  String moneyInput(Money value) {
    final decimal = NumberFormat.decimalPattern(localeName).symbols.DECIMAL_SEP;
    return value.toDecimalString().replaceAll('.', decimal);
  }
}
