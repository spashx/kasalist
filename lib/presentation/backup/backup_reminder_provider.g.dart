// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_reminder_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$inventoryItemCountHash() =>
    r'468264cd2e9b1e7d5c1b1ce315690fa1eae08f2d';

/// Number of items in the inventory -- RQ-BCK-004.
///
/// Copied from [inventoryItemCount].
@ProviderFor(inventoryItemCount)
final inventoryItemCountProvider = AutoDisposeStreamProvider<int>.internal(
  inventoryItemCount,
  name: r'inventoryItemCountProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$inventoryItemCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef InventoryItemCountRef = AutoDisposeStreamProviderRef<int>;
String _$backupReminderDueHash() => r'08cb2717fd974ed79f5b33d3c61987809079f2d1';

/// True when the backup reminder should be offered -- RQ-BCK-004 / DEC-BCK-005.
///
/// Does not account for the session dismissal: combine with
/// [backupReminderDismissedProvider].
///
/// Copied from [backupReminderDue].
@ProviderFor(backupReminderDue)
final backupReminderDueProvider = AutoDisposeProvider<bool>.internal(
  backupReminderDue,
  name: r'backupReminderDueProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$backupReminderDueHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BackupReminderDueRef = AutoDisposeProviderRef<bool>;
String _$backupReminderDismissedHash() =>
    r'b24425703f196060c6a286bec2f7eceb01c424b9';

/// Whether the user dismissed the reminder during this session (not
/// persisted, so hidden until restart) -- RQ-BCK-004 / RQ-BCK-005 / DEC-BCK-005.
///
/// Copied from [BackupReminderDismissed].
@ProviderFor(BackupReminderDismissed)
final backupReminderDismissedProvider =
    NotifierProvider<BackupReminderDismissed, bool>.internal(
      BackupReminderDismissed.new,
      name: r'backupReminderDismissedProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$backupReminderDismissedHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BackupReminderDismissed = Notifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
