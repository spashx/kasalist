// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004
// Widget tests of SettingsScreen with an in-memory database.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/common/locale_provider.dart';
import 'package:flutins/presentation/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004
class _App extends ConsumerWidget {
  const _App();

  // RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    locale: ref.watch(localeProvider) ?? const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const SettingsScreen(),
  );
}

// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-BCK-004
void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() async => db.close());

  Future<ProviderContainer> pump(
    WidgetTester tester, [
    AppSettings? initial,
  ]) async {
    // Tall surface so the whole ListView is built.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    if (initial != null) {
      await tester.runAsync(
        () => container.read(settingsRepositoryProvider).save(initial),
      );
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const _App()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  group('RQ-SET-002 SettingsScreen display', () {
    testWidgets('Given saved owner info, When opened, Then fields show it', (
      tester,
    ) async {
      await pump(
        tester,
        const AppSettings(ownerName: 'Jane', policyNumber: 'P1'),
      );
      expect(find.widgetWithText(TextField, 'Jane'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'P1'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Given EUR, When opened, Then currency shows code and symbol', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('EUR (€)'), findsOneWidget);
    });

    testWidgets(
      'Given typed owner name, When field loses focus, Then persisted',
      (tester) async {
        final container = await pump(tester);
        await tester.tap(find.byKey(const Key('settingsOwnerName')));
        await tester.enterText(
          find.byKey(const Key('settingsOwnerName')),
          '  Bob ',
        );
        await tester.tap(find.byKey(const Key('settingsInsurerName')));
        await tester.pumpAndSettle();
        final s = await tester.runAsync(
          () => container.read(settingsRepositoryProvider).load(),
        );
        expect(s!.ownerName, 'Bob');
      },
    );
  });

  group('RQ-LNG-001 SettingsScreen language', () {
    testWidgets('Given English, When French selected, Then labels in French', (
      tester,
    ) async {
      final container = await pump(tester);
      await tester.tap(find.byKey(const Key('settingsLanguageDropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Français').last);
      await tester.pumpAndSettle();
      final s = await tester.runAsync(
        () => container.read(settingsRepositoryProvider).load(),
      );
      expect(s!.languageCode, 'fr');
      expect(find.text('Réglages'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
    });
  });

  group('RQ-BCK-004 SettingsScreen backup tile', () {
    testWidgets('Given no backup, When opened, Then shows no backup yet', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('No backup yet'), findsOneWidget);
    });

    testWidgets('Given a backup date, When opened, Then shows formatted date', (
      tester,
    ) async {
      await pump(
        tester,
        AppSettings(lastBackupAt: DateTime(2026, 3, 5, 14, 30)),
      );
      expect(find.textContaining('Last backup: Mar 5, 2026'), findsOneWidget);
    });
  });
}
