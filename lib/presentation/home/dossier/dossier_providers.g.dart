// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dossier_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dossierClockHash() => r'855f39dfe1ee0b776a9085d221f80e7ae5152cd1';

/// Clock of the dashboard, overridable in tests (RQ-DOS-004).
///
/// Copied from [dossierClock].
@ProviderFor(dossierClock)
final dossierClockProvider = AutoDisposeProvider<DateTime Function()>.internal(
  dossierClock,
  name: r'dossierClockProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dossierClockHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DossierClockRef = AutoDisposeProviderRef<DateTime Function()>;
String _$dossierSummaryHash() => r'7871ffe304d3b85018c0ca56efec41623ee0d8fc';

/// Summary of the whole inventory (not of the filtered list) -- RQ-DOS-002.
///
/// Copied from [dossierSummary].
@ProviderFor(dossierSummary)
final dossierSummaryProvider = AutoDisposeProvider<DossierSummary>.internal(
  dossierSummary,
  name: r'dossierSummaryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dossierSummaryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DossierSummaryRef = AutoDisposeProviderRef<DossierSummary>;
String _$warrantyAlertHash() => r'f4c367246902ea770f4811a0426a0e9fc1f7d78d';

/// Item to show in the warranty alert, or null -- RQ-DOS-004.
///
/// Copied from [warrantyAlert].
@ProviderFor(warrantyAlert)
final warrantyAlertProvider = AutoDisposeProvider<Item?>.internal(
  warrantyAlert,
  name: r'warrantyAlertProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$warrantyAlertHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WarrantyAlertRef = AutoDisposeProviderRef<Item?>;
String _$roomSummaryListHash() => r'0120ef35652ef38df0f3890bbd5eceada6c7db50';

/// "By room" cards -- RQ-SCR-011.
///
/// Copied from [roomSummaryList].
@ProviderFor(roomSummaryList)
final roomSummaryListProvider = AutoDisposeProvider<List<RoomSummary>>.internal(
  roomSummaryList,
  name: r'roomSummaryListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$roomSummaryListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RoomSummaryListRef = AutoDisposeProviderRef<List<RoomSummary>>;
String _$dashboardVisibleHash() => r'08a035c3c6c51355dd02872a2897fd3493317c0c';

/// True while no search, filter or selection is active (RQ-DOS-002 /
/// RQ-SCR-011): the dashboard is then shown above the collection.
///
/// Copied from [dashboardVisible].
@ProviderFor(dashboardVisible)
final dashboardVisibleProvider = AutoDisposeProvider<bool>.internal(
  dashboardVisible,
  name: r'dashboardVisibleProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dashboardVisibleHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DashboardVisibleRef = AutoDisposeProviderRef<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
