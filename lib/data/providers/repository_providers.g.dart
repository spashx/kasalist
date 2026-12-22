// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repository_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$itemRepositoryHash() => r'150d40828d49eb1f6694ffa1bfc9d24b41f81c73';

/// Provides the singleton [ItemRepository] backed by [ItemRepositoryImpl].
///
/// Depends on [appDatabaseProvider] which must be overridden in ProviderScope
/// at app startup (DEC-DAT-004).
/// RQ-OBJ-001 / RQ-TAG-001 / RQ-MED-001 / RQ-SET-003
///
/// Copied from [itemRepository].
@ProviderFor(itemRepository)
final itemRepositoryProvider = Provider<ItemRepository>.internal(
  itemRepository,
  name: r'itemRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$itemRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ItemRepositoryRef = ProviderRef<ItemRepository>;
String _$tagRepositoryHash() => r'63ed0caea505c198c5eca22f4978264327e9b291';

/// Provides the singleton [TagRepository] backed by [TagRepositoryImpl].
/// RQ-OBJ-001 / RQ-TAG-001 / RQ-MED-001 / RQ-SET-003
///
/// Copied from [tagRepository].
@ProviderFor(tagRepository)
final tagRepositoryProvider = Provider<TagRepository>.internal(
  tagRepository,
  name: r'tagRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$tagRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TagRepositoryRef = ProviderRef<TagRepository>;
String _$mediaRepositoryHash() => r'86b6d997db32f277b38a6927abb36b932bc00a39';

/// Provides the singleton [MediaRepository] backed by [MediaRepositoryImpl].
/// RQ-OBJ-001 / RQ-TAG-001 / RQ-MED-001 / RQ-SET-003
///
/// Copied from [mediaRepository].
@ProviderFor(mediaRepository)
final mediaRepositoryProvider = Provider<MediaRepository>.internal(
  mediaRepository,
  name: r'mediaRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mediaRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MediaRepositoryRef = ProviderRef<MediaRepository>;
String _$settingsRepositoryHash() =>
    r'74f5e38c75c381923cfd8c936369a97b79c079f1';

/// Settings persistence -- RQ-SET-003 / DEC-DAT-013.
///
/// Copied from [settingsRepository].
@ProviderFor(settingsRepository)
final settingsRepositoryProvider = Provider<SettingsRepository>.internal(
  settingsRepository,
  name: r'settingsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$settingsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SettingsRepositoryRef = ProviderRef<SettingsRepository>;
String _$appSettingsHash() => r'4e19cc65dff1981e29d3100fb9d3281635e180e3';

/// Current settings, updated on every change -- RQ-SET-003 / DEC-DAT-013.
///
/// Copied from [appSettings].
@ProviderFor(appSettings)
final appSettingsProvider = StreamProvider<AppSettings>.internal(
  appSettings,
  name: r'appSettingsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$appSettingsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AppSettingsRef = StreamProviderRef<AppSettings>;
String _$assignItemsAttributeUseCaseHash() =>
    r'08e745054b29d67d0d1d90b6d6877ef587679431';

/// Batch room / category / tag assignment -- RQ-SEL-006 / DEC-SEL-005.
///
/// Copied from [assignItemsAttributeUseCase].
@ProviderFor(assignItemsAttributeUseCase)
final assignItemsAttributeUseCaseProvider =
    Provider<AssignItemsAttributeUseCase>.internal(
      assignItemsAttributeUseCase,
      name: r'assignItemsAttributeUseCaseProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$assignItemsAttributeUseCaseHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AssignItemsAttributeUseCaseRef =
    ProviderRef<AssignItemsAttributeUseCase>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
