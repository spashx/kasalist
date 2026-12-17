// RQ-BCK-001 / RQ-BCK-002 / DEC-BCK-002
// Widget tests of the backup screen validation.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/services/backup_service.dart';
import 'package:flutins/presentation/backup/backup_screen.dart';

import '../../helpers/pump_app.dart';
import 'package:flutins/data/providers/backup_providers.dart';
import 'package:flutins/data/providers/export_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/repositories/settings_repository.dart';
import 'package:flutins/domain/services/share_service.dart';

const String _shortPassword = 'short';
const String _validPassword = 'long enough password';
const String _otherPassword = 'another long password';

// RQ-BCK-001 / RQ-BCK-002
Future<void> _pumpScreen(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(child: localizedApp(const BackupScreen())),
  );
}

// RQ-BCK-001 / RQ-BCK-002
Future<void> _tapCreate(WidgetTester tester) async {
  final create = find.text('Create backup');
  await tester.ensureVisible(create);
  await tester.tap(create);
  await tester.pump();
}

// RQ-BCK-001 / RQ-BCK-002
void main() {
  group('BackupScreen -- RQ-BCK-001 / RQ-BCK-002', () {
    testWidgets('Given the screen, When opened, Then both cards are shown', (
      tester,
    ) async {
      await _pumpScreen(tester);
      expect(find.text('Create a backup'), findsOneWidget);
      expect(find.text('Restore a backup'), findsOneWidget);
      expect(
        find.text('Without this password the backup cannot be restored.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Given a short password, When creating, Then a minimum length error is shown',
      (tester) async {
        await _pumpScreen(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          _shortPassword,
        );
        await _tapCreate(tester);
        expect(
          find.text(
            'At least ${BackupConstants.minPasswordLength} characters.',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Given different passwords, When creating, Then a mismatch error is shown',
      (tester) async {
        await _pumpScreen(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          _validPassword,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Confirm password'),
          _otherPassword,
        );
        await _tapCreate(tester);
        expect(find.text('Passwords do not match.'), findsOneWidget);
        expect(find.textContaining('At least'), findsNothing);
      },
    );

    testWidgets(
      'Given the password fields, When rendered, Then they are obscured',
      (tester) async {
        await _pumpScreen(tester);
        final fields = tester.widgetList<TextField>(find.byType(TextField));
        expect(fields.every((f) => f.obscureText), isTrue);
      },
    );
  });

  group('BackupScreen lastBackupAt -- RQ-BCK-004 (D4)', () {
    testWidgets('Given a created backup, When created then shared, Then '
        'lastBackupAt is set only after the share (D4)', (tester) async {
      final settings = _MemorySettings();
      final share = _RecordingShare();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            backupServiceProvider.overrideWithValue(_FakeBackup()),
            shareServiceProvider.overrideWithValue(share),
            settingsRepositoryProvider.overrideWithValue(settings),
          ],
          child: localizedApp(const BackupScreen()),
        ),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        _validPassword,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        _validPassword,
      );
      await _tapCreate(tester);
      await tester.pumpAndSettle();

      expect(find.text('Backup created'), findsOneWidget);
      expect(settings.current.lastBackupAt, isNull);

      final shareButton = find.text('Share');
      await tester.ensureVisible(shareButton);
      await tester.tap(shareButton);
      await tester.pumpAndSettle();

      expect(share.paths, ['/tmp/x.flutinsbackup']);
      expect(settings.current.lastBackupAt, isNotNull);
    });
  });
}

// RQ-BCK-001 / RQ-BCK-002
class _FakeBackup implements BackupService {
  // RQ-BCK-001 / RQ-BCK-002
  @override
  Future<String> createBackup(String password) async => '/tmp/x.flutinsbackup';

  // RQ-BCK-001 / RQ-BCK-002
  @override
  Future<BackupManifest> readManifest(String path) =>
      throw UnimplementedError();

  // RQ-BCK-001 / RQ-BCK-002
  @override
  Future<void> restore(String path, String password) =>
      throw UnimplementedError();
}

// RQ-BCK-001 / RQ-BCK-002
class _RecordingShare implements ShareService {
  final List<String> paths = [];

  // RQ-BCK-001 / RQ-BCK-002
  @override
  Future<void> shareFile(String filePath, {String subject = ''}) async =>
      paths.add(filePath);
}

// RQ-BCK-001 / RQ-BCK-002
class _MemorySettings implements SettingsRepository {
  AppSettings current = const AppSettings();

  // RQ-BCK-001 / RQ-BCK-002
  @override
  Stream<AppSettings> watch() => Stream.value(current);

  // RQ-BCK-001 / RQ-BCK-002
  @override
  Future<AppSettings> load() async => current;

  // RQ-BCK-001 / RQ-BCK-002
  @override
  Future<void> save(AppSettings settings) async => current = settings;
}
