// RQ-SET-002 / RQ-SET-003 / RQ-SCR-005 / RQ-SCR-008 / RQ-SEC-005 / RQ-BCK-004 / DEC-DAT-013 / RQ-OCR-010 / DEC-OCR-010
// RQ-SCR-014 / DEC-SCR-014
// Immutable user settings persisted in the encrypted database.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import '../value_objects/saved_search.dart';
import '../value_objects/sort_option.dart';

/// Layout of the main screen item list -- RQ-SCR-008.
///
/// Persisted by [name]; never rename a value.
enum ListLayout {
  list,
  grid;

  // RQ-SCR-008
  static ListLayout? fromName(String? value) {
    for (final layout in values) {
      if (layout.name == value) return layout;
    }
    return null;
  }
}

/// Currencies offered for the inventory -- RQ-SET-002 / DEC-NFR-017.
abstract final class SupportedCurrencies {
  SupportedCurrencies._();

  static const String defaultCode = 'EUR';
  static const List<String> codes = ['EUR', 'USD', 'GBP', 'CHF', 'CAD'];
}

/// Languages offered in settings -- RQ-LNG-001 / RQ-SET-002.
///
/// A `null` language code in [AppSettings] means "system default".
abstract final class SupportedLanguages {
  SupportedLanguages._();

  static const String english = 'en';
  static const String french = 'fr';
  static const List<String> codes = [english, french];
}

/// All user settings -- RQ-SET-003 / DEC-DAT-013.
class AppSettings {
  const AppSettings({
    this.languageCode,
    this.currencyCode = SupportedCurrencies.defaultCode,
    this.ownerName,
    this.ownerAddress,
    this.insurerName,
    this.policyNumber,
    this.sortOption = SortOption.defaultSort,
    this.listLayout = ListLayout.list,
    this.appLockEnabled = false,
    this.lastBackupAt,
    this.recognitionLanguageCode,
    this.savedSearches = const [],
  });

  /// Default settings used before anything is saved.
  static const AppSettings defaults = AppSettings();

  /// `null` = follow the operating system language (RQ-LNG-001).
  final String? languageCode;

  /// ISO 4217 code of the inventory currency (RQ-SET-002 / DEC-NFR-017).
  final String currencyCode;

  // Owner information printed in reports (RQ-SET-002 / RQ-EXP-007).
  final String? ownerName;
  final String? ownerAddress;
  final String? insurerName;
  final String? policyNumber;

  /// Last sort selected on the main screen (RQ-SCR-005).
  final SortOption sortOption;

  /// Last layout selected on the main screen (RQ-SCR-008).
  final ListLayout listLayout;

  /// Optional app lock (RQ-SEC-005); disabled by default.
  final bool appLockEnabled;

  /// Time of the last successful backup (RQ-BCK-004).
  final DateTime? lastBackupAt;

  /// Recognition language code; `null` = the application language
  /// (RQ-OCR-010 / DEC-OCR-010).
  final String? recognitionLanguageCode;

  /// Named searches recalled on the main screen, in insertion order
  /// (RQ-SCR-014 / DEC-SCR-014).
  final List<SavedSearch> savedSearches;

  static const Object _keep = Object();

  /// Returns a copy with the given fields replaced; nullable fields can be
  /// cleared by passing `null` explicitly.
  /// RQ-SET-003
  AppSettings copyWith({
    Object? languageCode = _keep,
    String? currencyCode,
    Object? ownerName = _keep,
    Object? ownerAddress = _keep,
    Object? insurerName = _keep,
    Object? policyNumber = _keep,
    SortOption? sortOption,
    ListLayout? listLayout,
    bool? appLockEnabled,
    Object? lastBackupAt = _keep,
    Object? recognitionLanguageCode = _keep,
    List<SavedSearch>? savedSearches,
  }) {
    T? pick<T>(Object? candidate, T? current) =>
        identical(candidate, _keep) ? current : candidate as T?;

    return AppSettings(
      languageCode: pick<String>(languageCode, this.languageCode),
      currencyCode: currencyCode ?? this.currencyCode,
      ownerName: pick<String>(ownerName, this.ownerName),
      ownerAddress: pick<String>(ownerAddress, this.ownerAddress),
      insurerName: pick<String>(insurerName, this.insurerName),
      policyNumber: pick<String>(policyNumber, this.policyNumber),
      sortOption: sortOption ?? this.sortOption,
      listLayout: listLayout ?? this.listLayout,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      lastBackupAt: pick<DateTime>(lastBackupAt, this.lastBackupAt),
      recognitionLanguageCode: pick<String>(
        recognitionLanguageCode,
        this.recognitionLanguageCode,
      ),
      savedSearches: savedSearches ?? this.savedSearches,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          languageCode == other.languageCode &&
          currencyCode == other.currencyCode &&
          ownerName == other.ownerName &&
          ownerAddress == other.ownerAddress &&
          insurerName == other.insurerName &&
          policyNumber == other.policyNumber &&
          sortOption == other.sortOption &&
          listLayout == other.listLayout &&
          appLockEnabled == other.appLockEnabled &&
          lastBackupAt == other.lastBackupAt &&
          recognitionLanguageCode == other.recognitionLanguageCode &&
          _sameList(savedSearches, other.savedSearches);

  /// Element-wise list equality (RQ-SCR-014 / DEC-SCR-014).
  static bool _sameList<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // RQ-SET-003
  @override
  int get hashCode => Object.hash(
    languageCode,
    currencyCode,
    ownerName,
    ownerAddress,
    insurerName,
    policyNumber,
    sortOption,
    listLayout,
    appLockEnabled,
    lastBackupAt,
    recognitionLanguageCode,
    Object.hashAll(savedSearches),
  );
}
