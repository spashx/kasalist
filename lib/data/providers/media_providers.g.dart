// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$mediaStoreHash() => r'de896546db1ab98e9a35fd4098217b21df263d39';

/// The encrypted media store -- D-85.
///
/// Created asynchronously in `main()` (the media key comes from the OS
/// keystore) and injected with `overrideWithValue`, like the database.
///
/// Copied from [mediaStore].
@ProviderFor(mediaStore)
final mediaStoreProvider = Provider<MediaStore>.internal(
  mediaStore,
  name: r'mediaStoreProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mediaStoreHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MediaStoreRef = ProviderRef<MediaStore>;
String _$deleteItemsUseCaseHash() =>
    r'68ba36981c98234a4a415db05d1f1e1bc99bda44';

/// Deletes items and their media files -- RQ-OBJ-010 / RQ-MED-005.
///
/// Copied from [deleteItemsUseCase].
@ProviderFor(deleteItemsUseCase)
final deleteItemsUseCaseProvider = Provider<DeleteItemsUseCase>.internal(
  deleteItemsUseCase,
  name: r'deleteItemsUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$deleteItemsUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DeleteItemsUseCaseRef = ProviderRef<DeleteItemsUseCase>;
String _$duplicateItemUseCaseHash() =>
    r'7d3900cd21dba05448d4aa14501a10fc27dda63c';

/// Duplicates an item and its media files -- RQ-OBJ-017.
///
/// Copied from [duplicateItemUseCase].
@ProviderFor(duplicateItemUseCase)
final duplicateItemUseCaseProvider = Provider<DuplicateItemUseCase>.internal(
  duplicateItemUseCase,
  name: r'duplicateItemUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$duplicateItemUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DuplicateItemUseCaseRef = ProviderRef<DuplicateItemUseCase>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
