// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'adjacent_items_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$adjacentItemsHash() => r'90c732307c1dc3f88e9a50c242390bd2914a4d29';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Neighbours of [itemId] in the displayed list (search, filters, sort) --
/// RQ-DET-007 / DEC-DET-004.
///
/// Copied from [adjacentItems].
@ProviderFor(adjacentItems)
const adjacentItemsProvider = AdjacentItemsFamily();

/// Neighbours of [itemId] in the displayed list (search, filters, sort) --
/// RQ-DET-007 / DEC-DET-004.
///
/// Copied from [adjacentItems].
class AdjacentItemsFamily extends Family<AdjacentItems> {
  /// Neighbours of [itemId] in the displayed list (search, filters, sort) --
  /// RQ-DET-007 / DEC-DET-004.
  ///
  /// Copied from [adjacentItems].
  const AdjacentItemsFamily();

  /// Neighbours of [itemId] in the displayed list (search, filters, sort) --
  /// RQ-DET-007 / DEC-DET-004.
  ///
  /// Copied from [adjacentItems].
  AdjacentItemsProvider call(String itemId) {
    return AdjacentItemsProvider(itemId);
  }

  @override
  AdjacentItemsProvider getProviderOverride(
    covariant AdjacentItemsProvider provider,
  ) {
    return call(provider.itemId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'adjacentItemsProvider';
}

/// Neighbours of [itemId] in the displayed list (search, filters, sort) --
/// RQ-DET-007 / DEC-DET-004.
///
/// Copied from [adjacentItems].
class AdjacentItemsProvider extends AutoDisposeProvider<AdjacentItems> {
  /// Neighbours of [itemId] in the displayed list (search, filters, sort) --
  /// RQ-DET-007 / DEC-DET-004.
  ///
  /// Copied from [adjacentItems].
  AdjacentItemsProvider(String itemId)
    : this._internal(
        (ref) => adjacentItems(ref as AdjacentItemsRef, itemId),
        from: adjacentItemsProvider,
        name: r'adjacentItemsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$adjacentItemsHash,
        dependencies: AdjacentItemsFamily._dependencies,
        allTransitiveDependencies:
            AdjacentItemsFamily._allTransitiveDependencies,
        itemId: itemId,
      );

  AdjacentItemsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.itemId,
  }) : super.internal();

  final String itemId;

  @override
  Override overrideWith(
    AdjacentItems Function(AdjacentItemsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AdjacentItemsProvider._internal(
        (ref) => create(ref as AdjacentItemsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        itemId: itemId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<AdjacentItems> createElement() {
    return _AdjacentItemsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AdjacentItemsProvider && other.itemId == itemId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, itemId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AdjacentItemsRef on AutoDisposeProviderRef<AdjacentItems> {
  /// The parameter `itemId` of this provider.
  String get itemId;
}

class _AdjacentItemsProviderElement
    extends AutoDisposeProviderElement<AdjacentItems>
    with AdjacentItemsRef {
  _AdjacentItemsProviderElement(super.provider);

  @override
  String get itemId => (origin as AdjacentItemsProvider).itemId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
