// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$itemFormControllerHash() =>
    r'818e4046f4616b5e1866da588ca812e5e5f6be23';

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

abstract class _$ItemFormController
    extends BuildlessAutoDisposeAsyncNotifier<ItemFormState> {
  late final String? itemId;
  late final String? initialRoom;

  FutureOr<ItemFormState> build({String? itemId, String? initialRoom});
}

/// Manages the mutable draft [ItemFormState] during item create/edit -- DEC-OBJ-003 / DEC-OBJ-005.
///
/// Parameterised by [itemId]:
/// - `null` (create mode): build returns a blank [ItemFormState], whose room is
///   [initialRoom] in room inventory mode (RQ-INV-001 / DEC-INV-003).
/// - non-null (edit mode -- RQ-OBJ-009): build loads the item from the
///   repository and returns [ItemFormState.fromItem].
///
/// Auto-disposed: each form navigation gets a fresh draft; no stale data leaks.
///
/// Copied from [ItemFormController].
@ProviderFor(ItemFormController)
const itemFormControllerProvider = ItemFormControllerFamily();

/// Manages the mutable draft [ItemFormState] during item create/edit -- DEC-OBJ-003 / DEC-OBJ-005.
///
/// Parameterised by [itemId]:
/// - `null` (create mode): build returns a blank [ItemFormState], whose room is
///   [initialRoom] in room inventory mode (RQ-INV-001 / DEC-INV-003).
/// - non-null (edit mode -- RQ-OBJ-009): build loads the item from the
///   repository and returns [ItemFormState.fromItem].
///
/// Auto-disposed: each form navigation gets a fresh draft; no stale data leaks.
///
/// Copied from [ItemFormController].
class ItemFormControllerFamily extends Family<AsyncValue<ItemFormState>> {
  /// Manages the mutable draft [ItemFormState] during item create/edit -- DEC-OBJ-003 / DEC-OBJ-005.
  ///
  /// Parameterised by [itemId]:
  /// - `null` (create mode): build returns a blank [ItemFormState], whose room is
  ///   [initialRoom] in room inventory mode (RQ-INV-001 / DEC-INV-003).
  /// - non-null (edit mode -- RQ-OBJ-009): build loads the item from the
  ///   repository and returns [ItemFormState.fromItem].
  ///
  /// Auto-disposed: each form navigation gets a fresh draft; no stale data leaks.
  ///
  /// Copied from [ItemFormController].
  const ItemFormControllerFamily();

  /// Manages the mutable draft [ItemFormState] during item create/edit -- DEC-OBJ-003 / DEC-OBJ-005.
  ///
  /// Parameterised by [itemId]:
  /// - `null` (create mode): build returns a blank [ItemFormState], whose room is
  ///   [initialRoom] in room inventory mode (RQ-INV-001 / DEC-INV-003).
  /// - non-null (edit mode -- RQ-OBJ-009): build loads the item from the
  ///   repository and returns [ItemFormState.fromItem].
  ///
  /// Auto-disposed: each form navigation gets a fresh draft; no stale data leaks.
  ///
  /// Copied from [ItemFormController].
  ItemFormControllerProvider call({String? itemId, String? initialRoom}) {
    return ItemFormControllerProvider(itemId: itemId, initialRoom: initialRoom);
  }

  @override
  ItemFormControllerProvider getProviderOverride(
    covariant ItemFormControllerProvider provider,
  ) {
    return call(itemId: provider.itemId, initialRoom: provider.initialRoom);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'itemFormControllerProvider';
}

/// Manages the mutable draft [ItemFormState] during item create/edit -- DEC-OBJ-003 / DEC-OBJ-005.
///
/// Parameterised by [itemId]:
/// - `null` (create mode): build returns a blank [ItemFormState], whose room is
///   [initialRoom] in room inventory mode (RQ-INV-001 / DEC-INV-003).
/// - non-null (edit mode -- RQ-OBJ-009): build loads the item from the
///   repository and returns [ItemFormState.fromItem].
///
/// Auto-disposed: each form navigation gets a fresh draft; no stale data leaks.
///
/// Copied from [ItemFormController].
class ItemFormControllerProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          ItemFormController,
          ItemFormState
        > {
  /// Manages the mutable draft [ItemFormState] during item create/edit -- DEC-OBJ-003 / DEC-OBJ-005.
  ///
  /// Parameterised by [itemId]:
  /// - `null` (create mode): build returns a blank [ItemFormState], whose room is
  ///   [initialRoom] in room inventory mode (RQ-INV-001 / DEC-INV-003).
  /// - non-null (edit mode -- RQ-OBJ-009): build loads the item from the
  ///   repository and returns [ItemFormState.fromItem].
  ///
  /// Auto-disposed: each form navigation gets a fresh draft; no stale data leaks.
  ///
  /// Copied from [ItemFormController].
  ItemFormControllerProvider({String? itemId, String? initialRoom})
    : this._internal(
        () => ItemFormController()
          ..itemId = itemId
          ..initialRoom = initialRoom,
        from: itemFormControllerProvider,
        name: r'itemFormControllerProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$itemFormControllerHash,
        dependencies: ItemFormControllerFamily._dependencies,
        allTransitiveDependencies:
            ItemFormControllerFamily._allTransitiveDependencies,
        itemId: itemId,
        initialRoom: initialRoom,
      );

  ItemFormControllerProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.itemId,
    required this.initialRoom,
  }) : super.internal();

  final String? itemId;
  final String? initialRoom;

  @override
  FutureOr<ItemFormState> runNotifierBuild(
    covariant ItemFormController notifier,
  ) {
    return notifier.build(itemId: itemId, initialRoom: initialRoom);
  }

  @override
  Override overrideWith(ItemFormController Function() create) {
    return ProviderOverride(
      origin: this,
      override: ItemFormControllerProvider._internal(
        () => create()
          ..itemId = itemId
          ..initialRoom = initialRoom,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        itemId: itemId,
        initialRoom: initialRoom,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ItemFormController, ItemFormState>
  createElement() {
    return _ItemFormControllerProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ItemFormControllerProvider &&
        other.itemId == itemId &&
        other.initialRoom == initialRoom;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, itemId.hashCode);
    hash = _SystemHash.combine(hash, initialRoom.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ItemFormControllerRef
    on AutoDisposeAsyncNotifierProviderRef<ItemFormState> {
  /// The parameter `itemId` of this provider.
  String? get itemId;

  /// The parameter `initialRoom` of this provider.
  String? get initialRoom;
}

class _ItemFormControllerProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          ItemFormController,
          ItemFormState
        >
    with ItemFormControllerRef {
  _ItemFormControllerProviderElement(super.provider);

  @override
  String? get itemId => (origin as ItemFormControllerProvider).itemId;
  @override
  String? get initialRoom => (origin as ItemFormControllerProvider).initialRoom;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
