// RQ-SEC-005 / RQ-SET-002 / DEC-SEC-004 / RQ-SEC-006
// Widget tests of the app lock switch in SettingsScreen.
// Generated with Claude Code

import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/device_auth_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/presentation/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';
import '../app_lock/fakes.dart';

// RQ-SEC-005 / RQ-SET-002
void main() {
  group('RQ-SEC-005 settings app lock switch', () {
    Future<ProviderContainer> pump(
      WidgetTester tester,
      FakeDeviceAuthenticator auth,
    ) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final db = createTestDatabase();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          deviceAuthenticatorProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: localizedApp(const SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    Finder switchTile() => find.byKey(const Key('settingsAppLockSwitch'));

    Future<bool> persisted(WidgetTester tester, ProviderContainer c) async =>
        (await tester.runAsync(
          () => c.read(settingsRepositoryProvider).load(),
        ))!.appLockEnabled;

    testWidgets(
      'Given no device authentication, When opened, Then switch is disabled',
      (tester) async {
        await pump(tester, FakeDeviceAuthenticator(supported: false));
        expect(
          find.text('No device authentication is available on this device'),
          findsOneWidget,
        );
        expect(tester.widget<SwitchListTile>(switchTile()).onChanged, isNull);
      },
    );

    testWidgets(
      'Given authentication succeeds, When enabling, Then lock is persisted',
      (tester) async {
        final auth = FakeDeviceAuthenticator();
        final c = await pump(tester, auth);
        await tester.tap(switchTile());
        await tester.pumpAndSettle();
        expect(auth.reasons, hasLength(1));
        expect(await persisted(tester, c), isTrue);
      },
    );

    testWidgets(
      'Given authentication fails, When enabling, Then lock stays disabled',
      (tester) async {
        final auth = FakeDeviceAuthenticator(succeeds: false);
        final c = await pump(tester, auth);
        await tester.tap(switchTile());
        await tester.pumpAndSettle();
        expect(auth.reasons, hasLength(1));
        expect(await persisted(tester, c), isFalse);
      },
    );

    testWidgets(
      'Given lock enabled, When disabling, Then no authentication is asked',
      (tester) async {
        final auth = FakeDeviceAuthenticator();
        final c = await pump(tester, auth);
        await tester.tap(switchTile());
        await tester.pumpAndSettle();
        auth.reasons.clear();
        await tester.tap(switchTile());
        await tester.pumpAndSettle();
        expect(auth.reasons, isEmpty);
        expect(await persisted(tester, c), isFalse);
      },
    );
  });
}
