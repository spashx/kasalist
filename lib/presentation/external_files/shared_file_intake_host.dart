// RQ-MED-013 / RQ-SEC-005 / DEC-MED-015 / DEC-MED-016 / DEC-MED-013 / RQ-OBJ-022 / DEC-OBJ-013
// Receives the files shared by other applications (cold start and while
// running), waits for the app lock to be open, asks the destination and opens
// the item form with the files.
// Generated with Claude Code

import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../data/providers/external_file_providers.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/services/shared_file_source.dart';
import '../../domain/value_objects/external_file_batch.dart';
import '../app_lock/app_lock_controller.dart';
import '../common/l10n_extension.dart';
import '../home/pending_deletion_notifier.dart';
import 'item_picker_dialog.dart';
import 'shared_file_target_sheet.dart';

/// Wraps the home screen [child] and handles shared files one batch at a
/// time, only while the application is unlocked -- RQ-MED-013 / RQ-SEC-005 /
/// DEC-MED-015.
class SharedFileIntakeHost extends ConsumerStatefulWidget {
  const SharedFileIntakeHost({super.key, required this.child});

  final Widget child;

  // RQ-MED-013
  @override
  ConsumerState<SharedFileIntakeHost> createState() =>
      _SharedFileIntakeHostState();
}

// RQ-MED-013 / RQ-SEC-005 / DEC-MED-015
class _SharedFileIntakeHostState extends ConsumerState<SharedFileIntakeHost> {
  final Queue<ExternalFileBatch> _queue = Queue<ExternalFileBatch>();
  late final SharedFileSource _source;
  StreamSubscription<List<String>>? _subscription;
  bool _draining = false;

  // RQ-MED-013
  @override
  void initState() {
    super.initState();
    _source = ref.read(sharedFileSourceProvider);
    _subscription = _source.incomingFiles.listen(_receive);
    unawaited(_source.initialFiles().then(_receive));
  }

  // RQ-MED-013
  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  /// Classifies a share with the share policy, releases the ignored files at
  /// once and queues the batch -- RQ-MED-013 / DEC-MED-016.
  void _receive(List<String> paths) {
    if (paths.isEmpty || !mounted) return;
    final batch = ExternalFileBatch.classify(
      paths,
      ExternalFileIntakePolicy.share,
    );
    final kept = batch.allPaths.toSet();
    final ignored = [
      for (final path in paths)
        if (!kept.contains(path)) path,
    ];
    if (ignored.isNotEmpty) unawaited(_source.release(ignored));
    _queue.add(batch);
    unawaited(_drain());
  }

  /// Whether the application is unlocked -- RQ-SEC-005.
  bool get _unlocked =>
      ref.read(appLockControllerProvider) == AppLockState.unlocked;

  /// Handles the queued batches while unlocked -- RQ-MED-013 / RQ-SEC-005.
  Future<void> _drain() async {
    if (_draining) return;
    _draining = true;
    while (_queue.isNotEmpty && mounted && _unlocked) {
      await _handle(_queue.removeFirst());
    }
    _draining = false;
  }

  /// Reports ignored files, asks the destination and opens the creation or
  /// edit form with the batch; a cancelled choice releases the files --
  /// RQ-MED-013 / DEC-MED-015.
  Future<void> _handle(ExternalFileBatch batch) async {
    if (batch.ignoredCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.externalFilesIgnored(batch.ignoredCount)),
        ),
      );
    }
    if (batch.isEmpty) return;
    final location = await _chooseLocation();
    if (!mounted) return;
    if (location == null) {
      await _source.release(batch.allPaths);
      return;
    }
    // Not awaited: the next share must not wait for the form to close.
    unawaited(context.push(location, extra: batch));
  }

  /// Route of the chosen destination, or null when cancelled; items pending
  /// deletion are not offered -- RQ-MED-013 / RQ-OBJ-022 / DEC-OBJ-013.
  Future<String?> _chooseLocation() async {
    final target = await showSharedFileTargetSheet(context);
    switch (target) {
      case SharedFileTarget.newItem:
        return AppRoutes.itemCreate;
      case SharedFileTarget.existingItem:
        final stored = await ref
            .read(itemRepositoryProvider)
            .watchItems()
            .first;
        if (!mounted) return null;
        // RQ-OBJ-022 / DEC-OBJ-013: items pending deletion are not offered;
        // their media folder is about to be deleted.
        final pending = ref.read(pendingDeletionNotifierProvider);
        final items = [
          for (final item in stored)
            if (!pending.contains(item.id)) item,
        ];
        final id = await showItemPickerDialog(context, items);
        return id == null ? null : AppRoutes.itemEditOf(id);
      case null:
        return null;
    }
  }

  // RQ-MED-013 / RQ-SEC-005
  @override
  Widget build(BuildContext context) {
    ref.listen(appLockControllerProvider, (_, next) {
      if (next == AppLockState.unlocked) unawaited(_drain());
    });
    return widget.child;
  }
}
