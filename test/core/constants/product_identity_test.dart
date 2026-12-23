// RQ-NFR-008 / DEC-NFR-026 / DEC-NFR-027 / DEC-NFR-028 / DEC-NFR-030
// Product name "KasaList" shown to the user, and the technical identifiers
// that carry the data of a version named "Flutins" kept unchanged.
// Generated with Claude Code

import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/core/constants/app_constants.dart';
import 'package:flutins/data/backup/backup_service_impl.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/media/media_paths.dart';
import 'package:flutins/domain/services/backup_service.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';

const String _productName = 'KasaList';
const String _formerName = 'Flutins';
const String _legacyDatabaseFile = 'flutins.db';
const String _legacyBackupFormat = 'flutins-backup';
const String _legacyBackupVerifier = 'flutins-backup-v1';
const String _legacyBackupExtension = 'flutinsbackup';
const String _legacyTempFolder = 'flutins_tmp';
const String _legacyPackageId = 'com.spashx.flutins';
const String _windowsResource = 'windows/runner/Runner.rc';
const String _androidGradle = 'android/app/build.gradle.kts';
const String _androidManifest = 'android/app/src/main/AndroidManifest.xml';
const String _windowsMain = 'windows/runner/main.cpp';
const String _windowsCmake = 'windows/CMakeLists.txt';
const String _executableName = 'kasalist';
const List<String> _locales = ['en', 'fr'];
const String _repositoryUrl = 'https://github.com/spashx/kasalist';
const String _websiteUrl = 'https://spashx.github.io/kasalist/';
const String _sonarKey = 'spashx_kasalist';
const String _sonarProperties = 'sonar-project.properties';
const String _editorSettings = '.vscode/settings.json';
const String _websitePage = 'docs/index.html';
const List<String> _publicPages = ['README.md', 'README.fr.md', _websitePage];

/// Former repository, website or SonarCloud address.
/// RQ-NFR-008 / DEC-NFR-030
final RegExp _formerAddress = RegExp(
  r'spashx(\.github\.io)?/flutins|spashx_flutins',
);

/// Value of the VERSIONINFO string [key] in the Windows resource file.
/// RQ-NFR-008 / DEC-NFR-027
String? _versionValue(String rc, String key) =>
    RegExp('VALUE "$key", "([^"]*)"').firstMatch(rc)?.group(1);

// RQ-NFR-008 / DEC-NFR-026 / DEC-NFR-027 / DEC-NFR-028
void main() {
  group('Product name -- RQ-NFR-008 / DEC-NFR-026', () {
    test('Given the application constants, When the product name is read, '
        'Then it is "KasaList"', () {
      expect(AppConstants.appName, _productName);
    });

    for (final code in _locales) {
      test('Given the "$code" localisation, When the app title and the texts '
          'naming the product are read, Then they say "KasaList", never '
          '"Flutins"', () {
        final l10n = lookupAppLocalizations(Locale(code));
        final texts = [
          l10n.appTitle,
          l10n.exportShareSubject,
          l10n.lockTitle,
          l10n.backupInvalidFile,
        ];
        expect(l10n.appTitle, _productName);
        for (final text in texts) {
          expect(text, isNot(contains(_formerName)));
        }
        expect(texts.skip(1).every((t) => t.contains(_productName)), isTrue);
      });
    }

    test('Given the Android manifest, When the launcher label is read, Then '
        'it is "KasaList"', () {
      final manifest = File(_androidManifest).readAsStringSync();
      expect(manifest, contains('android:label="$_productName"'));
    });

    test('Given the Windows runner, When the window title and the file '
        'description are read, Then they are "KasaList"', () {
      final rc = File(_windowsResource).readAsStringSync();
      expect(_versionValue(rc, 'FileDescription'), _productName);
      expect(
        File(_windowsMain).readAsStringSync(),
        contains('window.Create(L"$_productName"'),
      );
    });

    test('Given the Windows build, When the executable name is read, Then it '
        'is "kasalist.exe"', () {
      final rc = File(_windowsResource).readAsStringSync();
      expect(
        File(_windowsCmake).readAsStringSync(),
        contains('set(BINARY_NAME "$_executableName")'),
      );
      expect(_versionValue(rc, 'OriginalFilename'), '$_executableName.exe');
    });
  });

  group('Public addresses -- RQ-NFR-008 / DEC-NFR-030', () {
    for (final page in _publicPages) {
      test('Given "$page", When its links are read, Then they use the '
          'kasalist repository and website, never the former address', () {
        final text = File(page).readAsStringSync();
        expect(text, contains(_repositoryUrl));
        expect(text, contains(_websiteUrl));
        expect(text, isNot(contains(_formerAddress)));
      });
    }

    test('Given the SonarCloud settings, When the project key is read, Then '
        'it is "spashx_kasalist"', () {
      for (final path in [_sonarProperties, _editorSettings]) {
        final text = File(path).readAsStringSync();
        expect(text, contains(_sonarKey));
        expect(text, isNot(contains(_formerAddress)));
      }
    });
  });

  group('Former data compatibility -- RQ-NFR-008 / DEC-NFR-027 / '
      'DEC-NFR-028', () {
    test('Given data written by the version named "Flutins", When the storage '
        'identifiers are read, Then the database, backup and temporary names '
        'are unchanged', () {
      expect(AppDatabaseConstants.databaseFileName, _legacyDatabaseFile);
      expect(BackupFormat.formatName, _legacyBackupFormat);
      expect(BackupFormat.verifierText, _legacyBackupVerifier);
      expect(BackupConstants.fileExtension, _legacyBackupExtension);
      expect(MediaPaths.tempFolderName, _legacyTempFolder);
    });

    test('Given the Android build, When the application id and namespace are '
        'read, Then they stay "com.spashx.flutins" so that KasaList upgrades '
        'the installed application', () {
      final gradle = File(_androidGradle).readAsStringSync();
      expect(gradle, contains('applicationId = "$_legacyPackageId"'));
      expect(gradle, contains('namespace = "$_legacyPackageId"'));
      expect(AppConstants.packageId, _legacyPackageId);
    });

    test('Given the Windows resource, When CompanyName and ProductName are '
        'read, Then they stay "com.spashx" and "flutins", which name the '
        'application data directory and its secure-storage file', () {
      final rc = File(_windowsResource).readAsStringSync();
      expect(_versionValue(rc, 'CompanyName'), 'com.spashx');
      expect(_versionValue(rc, 'ProductName'), 'flutins');
    });
  });
}
