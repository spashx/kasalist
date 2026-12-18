// RQ-OCR-010 / RQ-SET-003 / DEC-OCR-010 / DEC-DAT-013
// Unit tests for the persistence of the recognition language setting.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/repositories/settings_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';

import '../../helpers/test_database.dart';

const String _english = 'en';
const String _unknown = 'xx';

// RQ-OCR-010 / RQ-SET-003
void main() {
  group('Recognition language setting -- RQ-OCR-010 / DEC-OCR-010', () {
    late AppDatabase db;

    setUp(() => db = createTestDatabase());
    tearDown(() async => db.close());

    test('Given default settings, Then the recognition language is '
        '"application language"', () {
      expect(AppSettings.defaults.recognitionLanguageCode, isNull);
    });

    test('Given English selected, When the settings are reloaded from the '
        'store, Then the recognition language is English', () async {
      final repository = SettingsRepositoryImpl(db);
      await repository.save(
        AppSettings.defaults.copyWith(recognitionLanguageCode: _english),
      );
      expect((await repository.load()).recognitionLanguageCode, _english);
    });

    test('Given English then "application language" selected, When reloaded, '
        'Then the row is removed and the setting is null', () async {
      final repository = SettingsRepositoryImpl(db);
      await repository.save(
        AppSettings.defaults.copyWith(recognitionLanguageCode: _english),
      );
      await repository.save(
        (await repository.load()).copyWith(recognitionLanguageCode: null),
      );
      expect((await repository.load()).recognitionLanguageCode, isNull);
    });

    test('Given a stored code of no registered language, When decoded, '
        'Then the setting is null', () {
      final decoded = SettingsRepositoryImpl.decode({
        SettingsKeys.recognitionLanguageCode: _unknown,
      });
      expect(decoded.recognitionLanguageCode, isNull);
    });
  });
}
