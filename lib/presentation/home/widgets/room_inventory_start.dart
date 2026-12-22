// RQ-INV-001 / DEC-INV-005 / RQ-OBJ-018
// Start of a room inventory from the main screen: asks the room, rooms already
// used being suggested, then opens the inventory form.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../data/providers/repository_providers.dart';
import '../../common/l10n_extension.dart';
import '../../item_form/item_form_controller.dart';
import 'batch_edit_dialogs.dart';

/// Asks the room to inventory and opens its inventory form; does nothing when
/// cancelled -- RQ-INV-001 / DEC-INV-005.
Future<void> startRoomInventory(BuildContext context, WidgetRef ref) async {
  final items = await ref.read(itemRepositoryProvider).watchItems().first;
  if (!context.mounted) return;
  final l10n = context.l10n;
  final room = await showAssignValueDialog(
    context,
    title: l10n.roomInventoryMenu,
    label: l10n.fieldRoom,
    options: ItemFormController.distinctSorted(items.map((i) => i.room ?? '')),
    confirmLabel: l10n.roomInventoryStart,
  );
  if (room == null || !context.mounted) return;
  await context.push<void>(AppRoutes.roomInventoryOf(room));
}
