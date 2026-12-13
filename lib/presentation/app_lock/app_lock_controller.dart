// RQ-SEC-005 / RQ-SEC-001 / D-97 / D-98 / D-99
// Lock state machine: launch lock, background grace period, authentication.
// Generated with Claude Code

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/constants/app_lock_constants.dart';
import '../../data/providers/device_auth_providers.dart';
import '../../data/providers/repository_providers.dart';

part 'app_lock_controller.g.dart';

/// Lock states -- RQ-SEC-005 / D-97.
enum AppLockState { unlocked, locked, authenticating }

/// Clock used to measure the time spent in background (injectable in tests).
@Riverpod(keepAlive: true)
DateTime Function() appLockClock(Ref ref) => DateTime.now;

/// App lock state machine -- RQ-SEC-005 / D-97.
///
/// Starts `locked` until the settings are known (safe default), then follows
/// `AppSettings.appLockEnabled`.
@Riverpod(keepAlive: true)
class AppLockController extends _$AppLockController {
  late final _LifecycleObserver _observer;
  bool _enabled = false;
  DateTime? _backgroundedAt;

  @override
  AppLockState build() {
    _observer = _LifecycleObserver(onLifecycleChanged);
    WidgetsBinding.instance.addObserver(_observer);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(_observer));

    ref.listen(appSettingsProvider, (previous, next) {
      final settings = next.valueOrNull;
      if (settings == null) return;
      final firstLoad = previous?.valueOrNull == null;
      _enabled = settings.appLockEnabled;
      if (!_enabled) {
        state = AppLockState.unlocked;
      } else if (!firstLoad && state == AppLockState.locked) {
        // Lock just switched on from settings (already authenticated, D-99).
        state = AppLockState.unlocked;
      }
    }, fireImmediately: false);

    final current = ref.read(appSettingsProvider).valueOrNull;
    if (current == null) return AppLockState.locked;
    _enabled = current.appLockEnabled;
    return _enabled ? AppLockState.locked : AppLockState.unlocked;
  }

  /// Applies an application lifecycle change -- RQ-SEC-005 / D-97.
  void onLifecycleChanged(AppLifecycleState lifecycle) {
    switch (lifecycle) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _backgroundedAt ??= ref.read(appLockClockProvider)();
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        if (since == null || !_enabled) return;
        final away = ref.read(appLockClockProvider)().difference(since);
        if (away > AppLockConstants.backgroundGracePeriod &&
            state == AppLockState.unlocked) {
          state = AppLockState.locked;
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  /// Asks the device to authenticate; returns whether it succeeded.
  ///
  /// On failure or cancellation the state stays `locked` -- RQ-SEC-005 / D-97.
  Future<bool> authenticate(String reason) async {
    if (state != AppLockState.locked) return state == AppLockState.unlocked;
    state = AppLockState.authenticating;
    final ok = await ref.read(deviceAuthenticatorProvider).authenticate(reason);
    state = ok ? AppLockState.unlocked : AppLockState.locked;
    return ok;
  }
}

class _LifecycleObserver with WidgetsBindingObserver {
  _LifecycleObserver(this._onChange);

  final void Function(AppLifecycleState) _onChange;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _onChange(state);
}
