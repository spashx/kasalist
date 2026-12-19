// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_search_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$savedSearchesHash() => r'8f00882d690b06bf17d43a3be3bc55a80cc2ffed';

/// Saved searches listed on the main screen -- RQ-SCR-014 / DEC-SCR-017.
///
/// Copied from [savedSearches].
@ProviderFor(savedSearches)
final savedSearchesProvider = AutoDisposeProvider<List<SavedSearch>>.internal(
  savedSearches,
  name: r'savedSearchesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$savedSearchesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SavedSearchesRef = AutoDisposeProviderRef<List<SavedSearch>>;
String _$savedSearchControllerHash() =>
    r'459654131589a68b247192cd500e982b4d0360de';

/// Saved search intents -- RQ-SCR-014 / DEC-SCR-014.
///
/// Copied from [SavedSearchController].
@ProviderFor(SavedSearchController)
final savedSearchControllerProvider =
    AutoDisposeAsyncNotifierProvider<SavedSearchController, void>.internal(
      SavedSearchController.new,
      name: r'savedSearchControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$savedSearchControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SavedSearchController = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
