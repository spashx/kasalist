// RQ-SEC-005 / DEC-SEC-003 / RQ-SEC-007
// Widget tests of the lock overlay: content hidden while locked.
// Generated with Claude Code

import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/device_auth_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/presentation/app_lock/app_lock_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';
import 'fakes.dart';

// RQ-SEC-005
void main() {
  group('RQ-SEC-005 lock overlay', () {
    Future<FakeDeviceAuthenticator> pump(
      WidgetTester tester, {
      required bool succeeds,
    }) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      final auth = FakeDeviceAuthenticator(succeeds: succeeds);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          deviceAuthenticatorProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(() async {
        await container
            .read(settingsRepositoryProvider)
            .save(const AppSettings(appLockEnabled: true));
        await container.read(appSettingsProvider.future);
      });
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: localizedApp(
            const AppLockOverlay(child: Center(child: Text('SECRET'))),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return auth;
    }

    testWidgets(
      'Given lock enabled and failing auth, When shown, Then content hidden '
      'and error displayed',
      (tester) async {
        final auth = await pump(tester, succeeds: false);
        // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
        expect(find.text('KasaList is locked'), findsOneWidget);
        expect(find.text('SECRET'), findsNothing);
        expect(find.text('Authentication failed. Try again.'), findsOneWidget);
        expect(auth.reasons, hasLength(1)); // auto-prompt once
      },
    );

    testWidgets(
      'Given lock enabled, When authentication succeeds, Then content shown',
      (tester) async {
        await pump(tester, succeeds: true);
        // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
        expect(find.text('KasaList is locked'), findsNothing);
        expect(find.text('SECRET'), findsOneWidget);
      },
    );

    testWidgets(
      'Given failed auto-prompt, When tapping Unlock with success, Then '
      'content shown',
      (tester) async {
        final auth = await pump(tester, succeeds: false);
        auth.succeeds = true;
        await tester.tap(find.text('Unlock'));
        await tester.pump();
        await tester.pump();
        expect(find.text('SECRET'), findsOneWidget);
      },
    );
  });

  group('RQ-SEC-005 launch without prompt when disabled (D13)', () {
    testWidgets('Given lock disabled, When launching, Then authenticate is '
        'never called and content is shown (D13)', (tester) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      final auth = FakeDeviceAuthenticator();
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
          child: localizedApp(
            const AppLockOverlay(child: Center(child: Text('SECRET'))),
          ),
        ),
      );
      // Settings not loaded yet: opaque pending screen, no prompt, no content.
      expect(find.byKey(const Key('lockPendingScreen')), findsOneWidget);
      expect(find.text('SECRET'), findsNothing);
      await tester.runAsync(() => container.read(appSettingsProvider.future));
      await tester.pump();
      await tester.pump();

      expect(auth.reasons, isEmpty);
      expect(find.text('SECRET'), findsOneWidget);
    });

    testWidgets('Given lock enabled, When settings load, Then the prompt '
        'appears exactly once (D13)', (tester) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      final auth = FakeDeviceAuthenticator(succeeds: false);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          deviceAuthenticatorProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);
      await tester.runAsync(
        () => container
            .read(settingsRepositoryProvider)
            .save(const AppSettings(appLockEnabled: true)),
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: localizedApp(
            const AppLockOverlay(child: Center(child: Text('SECRET'))),
          ),
        ),
      );
      expect(auth.reasons, isEmpty);
      await tester.runAsync(() => container.read(appSettingsProvider.future));
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(auth.reasons, hasLength(1));
      expect(find.text('SECRET'), findsNothing);
    });
  });
}
