// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_deletion_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$pendingDeletionNotifierHash() =>
    r'edce91e9936129c8bbab1c3ffcf1dc350c48159e';

/// Ids of the items whose deletion is confirmed but still undoable
/// -- RQ-OBJ-022 / DEC-OBJ-012.
///
/// Kept alive so that a deletion started from a closed detail screen still
/// completes. Disposing the container (application closed) cancels the
/// timers: the items then simply remain stored.
///
/// Copied from [PendingDeletionNotifier].
@ProviderFor(PendingDeletionNotifier)
final pendingDeletionNotifierProvider =
    NotifierProvider<PendingDeletionNotifier, Set<String>>.internal(
      PendingDeletionNotifier.new,
      name: r'pendingDeletionNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$pendingDeletionNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$PendingDeletionNotifier = Notifier<Set<String>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
