// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / RQ-SEC-005 / D-79 / D-84 / D-99
// Intent methods that update and persist a single user setting.
// Generated with Claude Code

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/repository_providers.dart';
import '../../domain/entities/app_settings.dart';

part 'settings_controller.g.dart';

/// Writes settings changes -- RQ-SET-001 / RQ-SET-002.
///
/// Reading is done through `appSettingsProvider`; every setter loads the
/// current settings, applies `copyWith` and saves (D-79).
@riverpod
class SettingsController extends _$SettingsController {
  @override
  FutureOr<void> build() {}

  Future<void> _update(AppSettings Function(AppSettings) change) async {
    final repository = ref.read(settingsRepositoryProvider);
    final current = await repository.load();
    await repository.save(change(current));
  }

  /// Blank text means "not provided" and is stored as `null`.
  static String? _clean(String? text) {
    final trimmed = text?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Sets the UI language; `null` follows the system -- RQ-LNG-001.
  Future<void> setLanguage(String? code) =>
      _update((s) => s.copyWith(languageCode: code));

  /// Sets the inventory currency -- RQ-SET-002 / D-67.
  Future<void> setCurrency(String code) =>
      _update((s) => s.copyWith(currencyCode: code));

  /// Sets the owner name printed in reports -- RQ-SET-002.
  Future<void> setOwnerName(String? text) =>
      _update((s) => s.copyWith(ownerName: _clean(text)));

  /// Sets the owner postal address -- RQ-SET-002.
  Future<void> setOwnerAddress(String? text) =>
      _update((s) => s.copyWith(ownerAddress: _clean(text)));

  /// Sets the insurer name -- RQ-SET-002.
  Future<void> setInsurerName(String? text) =>
      _update((s) => s.copyWith(insurerName: _clean(text)));

  /// Sets the policy number -- RQ-SET-002.
  Future<void> setPolicyNumber(String? text) =>
      _update((s) => s.copyWith(policyNumber: _clean(text)));

  /// Persists the app lock switch -- RQ-SEC-005 / D-99.
  Future<void> setAppLockEnabled(bool enabled) =>
      _update((s) => s.copyWith(appLockEnabled: enabled));
}
