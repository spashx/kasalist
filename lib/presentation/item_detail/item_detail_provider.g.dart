// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_detail_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$itemDetailHash() => r'23a5423cc48e211f0a3210e9671932a544b05105';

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

/// Emits the item [id] on every change, `null` once deleted -- RQ-DET-001.
///
/// Copied from [itemDetail].
@ProviderFor(itemDetail)
const itemDetailProvider = ItemDetailFamily();

/// Emits the item [id] on every change, `null` once deleted -- RQ-DET-001.
///
/// Copied from [itemDetail].
class ItemDetailFamily extends Family<AsyncValue<Item?>> {
  /// Emits the item [id] on every change, `null` once deleted -- RQ-DET-001.
  ///
  /// Copied from [itemDetail].
  const ItemDetailFamily();

  /// Emits the item [id] on every change, `null` once deleted -- RQ-DET-001.
  ///
  /// Copied from [itemDetail].
  ItemDetailProvider call(String id) {
    return ItemDetailProvider(id);
  }

  @override
  ItemDetailProvider getProviderOverride(
    covariant ItemDetailProvider provider,
  ) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'itemDetailProvider';
}

/// Emits the item [id] on every change, `null` once deleted -- RQ-DET-001.
///
/// Copied from [itemDetail].
class ItemDetailProvider extends AutoDisposeStreamProvider<Item?> {
  /// Emits the item [id] on every change, `null` once deleted -- RQ-DET-001.
  ///
  /// Copied from [itemDetail].
  ItemDetailProvider(String id)
    : this._internal(
        (ref) => itemDetail(ref as ItemDetailRef, id),
        from: itemDetailProvider,
        name: r'itemDetailProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$itemDetailHash,
        dependencies: ItemDetailFamily._dependencies,
        allTransitiveDependencies: ItemDetailFamily._allTransitiveDependencies,
        id: id,
      );

  ItemDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final String id;

  @override
  Override overrideWith(Stream<Item?> Function(ItemDetailRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: ItemDetailProvider._internal(
        (ref) => create(ref as ItemDetailRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<Item?> createElement() {
    return _ItemDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ItemDetailProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ItemDetailRef on AutoDisposeStreamProviderRef<Item?> {
  /// The parameter `id` of this provider.
  String get id;
}

class _ItemDetailProviderElement extends AutoDisposeStreamProviderElement<Item?>
    with ItemDetailRef {
  _ItemDetailProviderElement(super.provider);

  @override
  String get id => (origin as ItemDetailProvider).id;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
