// RQ-SEC-005 / DEC-SEC-002 / RQ-SEC-007
// State machine tests of AppLockController with fake authenticator and clock.
// Generated with Claude Code

import 'package:flutins/core/constants/app_lock_constants.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/device_auth_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/presentation/app_lock/app_lock_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';
import 'fakes.dart';

// RQ-SEC-005
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeDeviceAuthenticator auth;
  late DateTime now;

  Future<ProviderContainer> make(bool enabled) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    auth = FakeDeviceAuthenticator();
    now = DateTime(2026, 1, 1, 12);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        deviceAuthenticatorProvider.overrideWithValue(auth),
        appLockClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(settingsRepositoryProvider)
        .save(AppSettings(appLockEnabled: enabled));
    await container.read(appSettingsProvider.future);
    return container;
  }

  AppLockState stateOf(ProviderContainer c) =>
      c.read(appLockControllerProvider);
  AppLockController ctl(ProviderContainer c) =>
      c.read(appLockControllerProvider.notifier);

  group('RQ-SEC-005 AppLockController', () {
    test('Given lock enabled, When launching, Then state is locked', () async {
      final c = await make(true);
      expect(stateOf(c), AppLockState.locked);
    });

    test('Given lock disabled, When launching, Then unlocked', () async {
      final c = await make(false);
      expect(stateOf(c), AppLockState.unlocked);
    });

    test('Given locked, When authentication succeeds, Then unlocked', () async {
      final c = await make(true);
      final ok = await ctl(c).authenticate('why');
      expect(ok, isTrue);
      expect(stateOf(c), AppLockState.unlocked);
      expect(auth.reasons, ['why']);
    });

    test(
      'Given locked, When authentication fails, Then stays locked',
      () async {
        final c = await make(true);
        auth.succeeds = false;
        final ok = await ctl(c).authenticate('why');
        expect(ok, isFalse);
        expect(stateOf(c), AppLockState.locked);
      },
    );

    test(
      'Given unlocked, When resumed after exactly 60 s, Then unlocked',
      () async {
        final c = await make(true);
        await ctl(c).authenticate('why');
        ctl(c).onLifecycleChanged(AppLifecycleState.paused);
        now = now.add(AppLockConstants.backgroundGracePeriod);
        ctl(c).onLifecycleChanged(AppLifecycleState.resumed);
        expect(stateOf(c), AppLockState.unlocked);
      },
    );

    test(
      'Given unlocked, When resumed after more than 60 s, Then locked',
      () async {
        final c = await make(true);
        await ctl(c).authenticate('why');
        ctl(c).onLifecycleChanged(AppLifecycleState.hidden);
        now = now.add(const Duration(seconds: 61));
        ctl(c).onLifecycleChanged(AppLifecycleState.resumed);
        expect(stateOf(c), AppLockState.locked);
      },
    );

    test(
      'Given lock disabled, When resumed after long time, Then unlocked',
      () async {
        final c = await make(false);
        ctl(c).onLifecycleChanged(AppLifecycleState.paused);
        now = now.add(const Duration(hours: 1));
        ctl(c).onLifecycleChanged(AppLifecycleState.resumed);
        expect(stateOf(c), AppLockState.unlocked);
      },
    );

    test(
      'Given locked, When lock is disabled in settings, Then unlocked',
      () async {
        final c = await make(true);
        await c.read(settingsRepositoryProvider).save(const AppSettings());
        await c.read(appSettingsProvider.future);
        await Future<void>.delayed(Duration.zero);
        expect(stateOf(c), AppLockState.unlocked);
      },
    );
  });

  group('RQ-SEC-005 settings emissions (D2)', () {
    test('Given locked with lock enabled, When another setting changes, Then '
        'stays locked (D2)', () async {
      final c = await make(true);
      expect(stateOf(c), AppLockState.locked);
      await c
          .read(settingsRepositoryProvider)
          .save(
            AppSettings(appLockEnabled: true, lastBackupAt: DateTime.utc(2026)),
          );
      await c.read(appSettingsProvider.future);
      await Future<void>.delayed(Duration.zero);
      expect(stateOf(c), AppLockState.locked);
    });
  });
}
