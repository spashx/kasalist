// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'displayed_items_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$displayedItemsHash() => r'26680ceef214928a954d0f5562f3872c334e447c';

/// Sorted items narrowed by query and filters -- RQ-SCR-004 / RQ-SCR-007.
///
/// Summary, selection and "Select by..." all work on this list (DEC-SCR-007).
///
/// Copied from [displayedItems].
@ProviderFor(displayedItems)
final displayedItemsProvider =
    AutoDisposeProvider<AsyncValue<List<Item>>>.internal(
      displayedItems,
      name: r'displayedItemsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$displayedItemsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DisplayedItemsRef = AutoDisposeProviderRef<AsyncValue<List<Item>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
