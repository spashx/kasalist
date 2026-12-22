// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lock_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$appLockClockHash() => r'41bfbf68fae8f2e3341a1494506bdb6a4b20a5fa';

/// Clock used to measure the time spent in background (injectable in tests).
/// RQ-SEC-005 / RQ-SEC-001
///
/// Copied from [appLockClock].
@ProviderFor(appLockClock)
final appLockClockProvider = Provider<DateTime Function()>.internal(
  appLockClock,
  name: r'appLockClockProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$appLockClockHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AppLockClockRef = ProviderRef<DateTime Function()>;
String _$appLockControllerHash() => r'8f3823e10c636d55c1005bf9b0391c19a6ea1f5e';

/// App lock state machine -- RQ-SEC-005 / DEC-SEC-002.
///
/// Starts `pending` (opaque, no prompt) until the settings are known (safe default), then follows
/// `AppSettings.appLockEnabled`.
///
/// Copied from [AppLockController].
@ProviderFor(AppLockController)
final appLockControllerProvider =
    NotifierProvider<AppLockController, AppLockState>.internal(
      AppLockController.new,
      name: r'appLockControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$appLockControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AppLockController = Notifier<AppLockState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
