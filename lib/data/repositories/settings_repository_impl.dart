// RQ-SET-003 / RQ-SCR-005 / RQ-SCR-008 / DEC-DAT-013 / RQ-OCR-010 / DEC-OCR-010
// RQ-SCR-014 / DEC-SCR-014
// Drift-backed implementation of SettingsRepository (key/value encoding).
// Generated with Claude Code

import '../../domain/entities/app_settings.dart';
import '../../domain/recognition/recognition_languages.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/value_objects/sort_option.dart';
import '../database/app_database.dart';
import 'saved_search_codec.dart';

/// Storage keys of the `app_settings` table -- DEC-DAT-013.
///
/// Never rename a key: stored databases and backups reference them.
/// RQ-SET-003 / RQ-SCR-005 / RQ-SCR-008
abstract final class SettingsKeys {
  SettingsKeys._();

  static const String languageCode = 'language_code';
  static const String currencyCode = 'currency_code';
  static const String ownerName = 'owner_name';
  static const String ownerAddress = 'owner_address';
  static const String insurerName = 'insurer_name';
  static const String policyNumber = 'policy_number';
  static const String sortField = 'sort_field';
  static const String sortDirection = 'sort_direction';
  static const String listLayout = 'list_layout';
  static const String appLockEnabled = 'app_lock_enabled';
  static const String lastBackupAt = 'last_backup_at';
  // RQ-OCR-010 / DEC-OCR-010
  static const String recognitionLanguageCode = 'recognition_language_code';
  // RQ-SCR-014 / DEC-SCR-014: JSON array of saved searches.
  static const String savedSearches = 'saved_searches';

  /// Id of the last committed restore (RQ-BCK-003 / DEC-BCK-004); never decoded
  /// into [AppSettings].
  static const String restoreId = 'restore_id';

  static const String trueValue = 'true';
}

/// Maps [AppSettings] to and from `app_settings` rows -- RQ-SET-003 / DEC-DAT-013.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  final AppDatabase _db;

  // RQ-SET-003
  @override
  Stream<AppSettings> watch() =>
      _db.settingsDao.watchAll().map((rows) => decode(_toMap(rows)));

  // RQ-SET-003
  @override
  Future<AppSettings> load() async =>
      decode(_toMap(await _db.settingsDao.getAll()));

  // RQ-SET-003
  @override
  Future<void> save(AppSettings settings) =>
      _db.settingsDao.replaceAll(encode(settings));

  // RQ-SET-003
  static Map<String, String> _toMap(List<AppSettingRow> rows) => {
    for (final row in rows) row.key: row.value,
  };

  /// Converts settings to string values; null / blank values are omitted so
  /// that the corresponding rows are deleted.
  /// RQ-SET-003
  static Map<String, String> encode(AppSettings s) {
    final values = <String, String>{
      SettingsKeys.currencyCode: s.currencyCode,
      SettingsKeys.sortField: s.sortOption.field.name,
      SettingsKeys.sortDirection: s.sortOption.direction.name,
      SettingsKeys.listLayout: s.listLayout.name,
      SettingsKeys.appLockEnabled: s.appLockEnabled.toString(),
    };
    void putText(String key, String? value) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) values[key] = trimmed;
    }

    putText(SettingsKeys.languageCode, s.languageCode);
    putText(SettingsKeys.recognitionLanguageCode, s.recognitionLanguageCode);
    putText(SettingsKeys.ownerName, s.ownerName);
    putText(SettingsKeys.ownerAddress, s.ownerAddress);
    putText(SettingsKeys.insurerName, s.insurerName);
    putText(SettingsKeys.policyNumber, s.policyNumber);
    // RQ-SCR-014 / DEC-SCR-014: an empty list deletes the row.
    if (s.savedSearches.isNotEmpty) {
      values[SettingsKeys.savedSearches] = SavedSearchCodec.encode(
        s.savedSearches,
      );
    }
    if (s.lastBackupAt != null) {
      values[SettingsKeys.lastBackupAt] = s.lastBackupAt!
          .toUtc()
          .millisecondsSinceEpoch
          .toString();
    }
    return values;
  }

  /// Builds settings from stored values; unknown keys are ignored and
  /// missing or invalid values fall back to [AppSettings.defaults].
  /// RQ-SET-003
  static AppSettings decode(Map<String, String> values) {
    const d = AppSettings.defaults;
    final language = values[SettingsKeys.languageCode];
    final currency = values[SettingsKeys.currencyCode];
    final recognitionLanguage = values[SettingsKeys.recognitionLanguageCode];
    final backupMillis = int.tryParse(values[SettingsKeys.lastBackupAt] ?? '');

    return AppSettings(
      languageCode: SupportedLanguages.codes.contains(language)
          ? language
          : null,
      currencyCode: SupportedCurrencies.codes.contains(currency)
          ? currency!
          : d.currencyCode,
      ownerName: values[SettingsKeys.ownerName],
      ownerAddress: values[SettingsKeys.ownerAddress],
      insurerName: values[SettingsKeys.insurerName],
      policyNumber: values[SettingsKeys.policyNumber],
      sortOption: SortOption(
        field:
            ItemSortField.fromName(values[SettingsKeys.sortField]) ??
            d.sortOption.field,
        direction:
            SortDirection.fromName(values[SettingsKeys.sortDirection]) ??
            d.sortOption.direction,
      ),
      listLayout:
          ListLayout.fromName(values[SettingsKeys.listLayout]) ?? d.listLayout,
      appLockEnabled:
          values[SettingsKeys.appLockEnabled] == SettingsKeys.trueValue,
      lastBackupAt: backupMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(backupMillis, isUtc: true),
      // RQ-OCR-010: a code of no registered language falls back to null.
      recognitionLanguageCode:
          RecognitionLanguages.standard.byCode(recognitionLanguage) == null
          ? null
          : recognitionLanguage,
      // RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-016
      savedSearches: SavedSearchCodec.decode(
        values[SettingsKeys.savedSearches],
      ),
    );
  }
}
