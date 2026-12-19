// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_list_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$itemListNotifierHash() => r'39be1e83d6fe05b33ceef3dcfd6be47b88dda6be';

/// Stream-backed notifier that emits a sorted list of [Item] -- RQ-OBJ-007 / DEC-OBJ-002.
///
/// v2.0: the sort option comes from, and is saved to, the persisted settings
/// (RQ-SCR-005), and comparison follows DEC-NFR-019 (missing values last).
/// Call [setSort] to change sort field or direction at runtime (RQ-SCR-002).
/// Items held by [PendingDeletionNotifier] are excluded from the emitted list
/// (RQ-OBJ-022 / DEC-OBJ-013).
///
/// Copied from [ItemListNotifier].
@ProviderFor(ItemListNotifier)
final itemListNotifierProvider =
    AutoDisposeStreamNotifierProvider<ItemListNotifier, ItemListState>.internal(
      ItemListNotifier.new,
      name: r'itemListNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$itemListNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ItemListNotifier = AutoDisposeStreamNotifier<ItemListState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
